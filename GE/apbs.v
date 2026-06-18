`ifndef APBS__V
`define APBS__V

module apbs#(
    parameter APB_AW=16,
    parameter APB_DW=32
)(
    input                   clk,
    input                   rst_n,
    input                   psel,
    input                   pena,
    input [APB_AW-1:0]      paddr,
    input                   pwrite,
    input [APB_DW-1:0]      pwdata,
    output reg              pready,
    output reg [APB_DW-1:0] prdata,
    output                  poll
    output [APB_AW-1:0]     chain_base
);
    parameter OFFSET_REG_0=16'h1000;
    parameter OFFSET_REG_1=16'h1004;
    parameter OFFSET_REG_2=16'h1008;
    parameter OFFSET_REG_3=16'h100c;
    parameter OFFSET_REG_4=16'h1010;
    parameter OFFSET_REG_5=16'h1014;

/*
*       
*       | 31                          6|5-3|  1|  0|
*       +------------------------------+---+---+---+
* REG_0 |                 rsv                  | ST|
*       +--------------------------------------+---+
* REG_1 |               trig FSM                   |
*       +------------------------------------------+
* REG_2 |  base address of descriptor              |
*       +----------------------------------+---+---+
* REG_3 |                                  | SI|TFI|
*       +----------------------------------+---+---+
* REG_4 |                                  |SIE|TIE|
*       +------------------------------+-------+---+
* REG_5 |                              |  TRANS THR|
*       +------------------------------+--------+--+
*       
* SI:   Suspend Interrupt
* TFI:  Transmit Finish Interrupt
* SIE:  Suspend Interrupt Enable
* TIE:  Transmit Finish Interrupt Enable
*
*/

    reg[31:0]   reg_0;
    reg[31:0]   reg_1;
    reg[31:0]   reg_2;
    reg[31:0]   reg_3;
    reg[31:0]   reg_4;
    reg[31:0]   reg_5;
    
//  register block (apb slave) ... ...
    assign poll=|reg_1;
    always @(posedge clk or negedge rst_n) begin
        if (rst_n==1'b0) begin
            reg_0 <= 0;
            reg_1 <= 0;
            reg_2 <= 0;
            reg_3 <= 0;
            reg_4 <= 0;
            reg_5 <= 0;
            prdata <= 0;
            pready <= 1;
        end //  if (rst_n==1'b0) begin
        else begin
            if (psel&pena) begin
                if (pwrite==1'b1) begin  //  write
                    case (paddr)
                        OFFSET_REG_0: reg_0 <= pwdata;
                        OFFSET_REG_1: reg_1 <= pwdata;
                        OFFSET_REG_2: reg_2 <= pwdata;
                        OFFSET_REG_3: reg_3 <= pwdata;
                        OFFSET_REG_4: reg_4 <= pwdata;
                        OFFSET_REG_5: reg_5 <= pwdata;
                        default:;
                    endcase
                    pready <= 1'b1;
                end //  if (pwrite==1'b1) begin  //  write
                else begin                  //  read
                    case (paddr)
                        OFFSET_REG_0: prdata <= reg_0;
                        OFFSET_REG_1: prdata <= reg_1;
                        OFFSET_REG_2: prdata <= reg_2;
                        OFFSET_REG_3: prdata <= reg_3;
                        OFFSET_REG_4: prdata <= reg_4;
                        OFFSET_REG_5: prdata <= reg_5;
                        default:;
                    endcase
                    pready <= 1'b1;
                end //  if (pwrite==1'b1) begin ... end else
            end //  if (psel&pena) begin
        end //  if (rst_n==1'b0) begin ... end else
    end
//  ... ... register block (apb slave)

endmodule: apbs

`endif  //  `ifndef APBS__V
