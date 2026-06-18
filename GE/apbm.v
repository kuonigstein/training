`ifndef APBM__V
`define APBM__V

module apbm #(
    parameter APB_AW=10, 
    parameter APB_DW=8
)(
    input wire              clk,
    input wire              rst_n,

    input wire              req,
    input wire [APB_AW-1:0] addr,
    inout wire [APB_DW-1:0] data,
    output wire             rdy, 

    output reg              psel,
    output reg              pena,
    output reg              pwrite,
    output reg [APB_AW-1:0] paddr,
    input reg  [APB_DW-1:0] prdata,
    input reg               pready
);

    always @(posedge clk or negedge rst_n) begin
        if (rst_n==1'b0) begin
            paddr   <= 0;
            pwrite  <= 0;
            psel    <= 0;
            pena    <= 0;
        end else begin
            if (req==1'b1) begin
                psel    <= 1'b1;
                pwrite  <= 1'b0;
                paddr   <= addr;
                if (psel==1'b1)
                    pena <= 1'b1;
                if (pena==1'b1)
                    if (pready==1'b1) begin
                        pena <= 1'b0;
                    end    
            end
        end 
    end

    assign rdy = psel&pena&pready;
    assign data = prdata;

endmodule: apbm

`endif
