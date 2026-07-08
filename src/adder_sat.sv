/*
    Módulo: Ripple Carry Adder 
    Descripción: Saturador con ancho de palabra parametrizable utilizando como base el Ripple Carry Adder
    Realizado por: Luis Alberto Mena González
    Fecha: Junio/2026
*/
//Usando interface propuesta por el profe
module adder_sat#(
  parameter int WIDTH = 16
) (
  input  logic [WIDTH-1:0] srca,
  input  logic [WIDTH-1:0] srcb,
  input  logic             sat_to_max,      // Indicates if saturate to max value is enabled
  input  logic [WIDTH-1:0] max_sat_value,   // Max value to saturate result, should be > min_sat_value
  input  logic             sat_to_min,      // Indicates if saturate to min value is enabled
  input  logic [WIDTH-1:0] min_sat_value,   // Min value to saturate result, should be < max_sat_value
  input  logic             cin,
  input  logic             is_signed,
  output logic [WIDTH-1:0] result
);

logic [WIDTH-1:0] result_rca;
logic [WIDTH-1:0] result_sat_max_mux;
logic [WIDTH-1:0] result_sat_min_mux;
logic             sat_to_max_mux_sel;
logic             sat_to_min_mux_sel;
logic             ov_f_rca;           
logic             overflow_to_max;    
logic             overflow_to_min;    
logic             comp_max;          // result_rca >= max_sat_value (válido solo sin overflow)
logic             comp_min;          // result_rca <= min_sat_value (válido solo sin overflow)

rca#(.WIDTH(WIDTH))rca_module(
  .srca(srca),           // Operando 1
  .srcb(srcb),           // Operando 2
  .cin(cin),             // Carry de entrada
  .is_signed(is_signed), // Indica si la operacion es signed(1) o unsigned(0)
  .result(result_rca),   // Resultado
  .cout(),               // Carry de salida
  .zero_f(),             // Bandera de cero
  .ov_f(ov_f_rca)        // Bandera de overflow
);

// Detección de overflow. 
// Si el adder devuelve ov_f = 1 y la operacion no es signada (suma > 2^N-1) 
// por ende se supera cualquier valor posible para saturar al maximo
// Si el adder devuelve ov_f = 1 y la operacion es signada, se debe revisar el 
// bit mas significativo del resultado y si es 1 quiere decir que el bit de signo cambió
assign overflow_to_max = ov_f_rca && (!is_signed || result_rca[WIDTH-1]);

// Si el adder devuelve ov_f = 1 y la operacion es signada, se debe revisar el bit mas 
// significativo del resultado, si hay 1 quiere decir que el signó no cambió pero si el bit 
// más significativo es 0 quiere decir que el signo si cambió y hubo underflow
assign overflow_to_min = ov_f_rca && is_signed  && !result_rca[WIDTH-1];

// Comp max obtiene 1 si el resultado del adder es mayor o igual al valor máximo de saturación tanto para operaciones con y sin signo
// Comp min obtiene 1 si el resultado del adder es menor o igual al valor mínimo de saturación tanto para operaciones con y sin signo
assign comp_max = is_signed ? ($signed(result_rca) >= $signed(max_sat_value)) : (result_rca >= max_sat_value);
assign comp_min = is_signed ? ($signed(result_rca) <= $signed(min_sat_value)) : (result_rca <= min_sat_value);

// Generarcion de los selectores para saber si se tiene que saturar (max o min) o el resultado directo del adder
// Si la señal de saturar a max = 1 y hay ovf se debe saturar al valor máximo
// Si no hay ovf entonces se debe comparar el resultado con el valor máximo de saturación para saber si se debe saturar o no
assign sat_to_max_mux_sel = sat_to_max && (overflow_to_max || (!ov_f_rca && comp_max));

// Si el selector de saturar a max es 0 quiere decir que se debe saturar al minimo o pasar el resultado como sale del adder
assign sat_to_min_mux_sel = !sat_to_max_mux_sel && sat_to_min && (overflow_to_min || (!ov_f_rca && comp_min));

// Muxes 2 a 1 para seleccionar el resultado final utilizando como selector las señales de saturación
assign result_sat_max_mux = sat_to_max_mux_sel ? max_sat_value : result_rca;
assign result_sat_min_mux = sat_to_min_mux_sel ? min_sat_value : result_sat_max_mux;

assign result = result_sat_min_mux;

endmodule