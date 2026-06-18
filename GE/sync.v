`ifndef SYNC__V
`define SYNC__V

module sync#(
    parameter WIDTH=32,
    parameter STAGE=2
)(
    input               clk,
    input               rst_n,
    input [WIDTH-1:0]   sync_din,
    output[WIDTH-1:0]   sync_dout
);
    reg[WIDTH-1:0]  sync_dd[STAGE]; 

    always @(posedge clk or negedge rst_n) begin
        if (rst_n==1'b0) begin
            for (int i=1; i<STAGE; i=i+1)
                sync_dd[i] <= 0;
        end
        else begin
            sync_dd[0] <= sync_din;
            for (int i=1; i<STAGE; i=i+1)
                sync_dd[i] <= sync_dd[i-1];
        end
    end
    assign sync_dout = sync_dd[STAGE-1];

endmodule

`endif  //  `ifndef SYNC__V
