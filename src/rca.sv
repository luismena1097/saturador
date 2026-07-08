/*
    Módulo: Ripple Carry Adder 
    Descripción: Sumador parametrizable que utiliza como base el full_adder.sv
    Realizado por: Luis Alberto Mena González
    Fecha: Junio/2026
*/

//Usando interface propuesta por el profe
module rca#(
  parameter int WIDTH = 8                 // Ancho del adder
)(
  input  logic [WIDTH-1:0] srca,           // Operando 1
  input  logic [WIDTH-1:0] srcb,           // Operando 2
  input  logic             cin,            // Carry de entrada
  input  logic             is_signed,      // Indica si la operacion es signed(1) o unsigned(0)
  output logic [WIDTH-1:0] result,         // Resultado
  output logic             cout,           // Carry de salida
  output logic             zero_f,         // Bandera de cero
  output logic             ov_f            // Bandera de overflow
); 

logic [WIDTH:0] carry;
assign carry[0] = cin;

genvar i;

generate 
    for (i = 0; i < WIDTH; i = i + 1) begin : full_adder_chain
        full_adder fa (.a(srca[i]), .b(srcb[i]), .cin(carry[i]), .sum(result[i]), .cout(carry[i+1]));
    end
endgenerate

assign cout = carry[WIDTH];

assign zero_f = (result == '0);

assign ov_f = is_signed ? (carry[WIDTH-1] ^ carry[WIDTH]) : cout;

endmodule