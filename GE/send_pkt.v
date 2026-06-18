`ifndef SEND_PKT__V
`define SEND_PKT__V

module send_pkt#(
)(
    input           clk,
    input           rst_n,
    input           wr,
    input           first,
    input           last,
    input           rd,  
    input[31:0]     wdata,
    output reg[7:0] rdata 
);

    reg[2:0]    cstat;
    wire[2:0]   nstat;

    always @(posedge clk or negedge rst_n) 
        if (rst_n==1'b0)
            cstat <= 0;
        else
            cstat <= nstat;
    
    always @(*) begin
        nstat = 0;
        if (cstat==0) begin         //  IDLE
            if (wr==1) begin
                nstat = 1;
            end
        end
        else if (cstat==1) begin    //  SEND PKT

        end
    end

endmodule

`endif  //  `ifndef SEND_PKT__V
