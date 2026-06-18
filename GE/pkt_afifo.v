`ifndef PKT_AFIFO__V
`define PKT_AFIFO__V

module pkt_afifo#(
    parameter WD=128,   //  bit, max
    parameter DEP=2048  //  max
)(
    input               clk_wr,
    input               clk_rd,
    input               rst_n,
    input[WD-1:0]       din,
    input               wr,
    input               rd,
    output reg          vld,
    output reg[WD-1:0]  dout,
    output              full,
    output              afull,
    output              empty
);
    localparam      WP=$clog2(DEP);

    reg [WD-1:0]    fifo[0:DEP-1];
    reg [WP  :0]    wptr_bin, rptr_bin;
    wire[WP  :0]    wptr_gray, rptr_gray;
    reg [WP  :0]    wptr_gray_sync, rptr_gray_sync;
    wire[WP  :0]    wptr_sync_bin, rptr_sync_bin;

    function automatic [WP:0] bin2gray_func;
        input[WP:0] bin;
        input integer width;
        begin
            bin2gray_func = (bin ^ (bin>>1)) & ((1 << width) - 1);
        end
    endfunction

    function automatic [WP:0] gray2bin_func;
        input[WP:0] gray;
        input integer width;
        integer i;
        reg[WP:0] temp;
        begin
            temp = gray;
            for (i=width-2; i>=0; i=i-1) begin
                temp[i] = temp[i+1] ^ gray[i];
            end
            gray2bin_func = temp & ((1<<width)-1);
        end
    endfunction

    //  GRAYED WR POINTER
    assign wptr_gray = bin2gray_func(wptr_bin, WP+1);
    sync#(
        .WIDTH(WP+1),
        .STAGE(2)
    ) u_sync_wr (.clk(clk_rd), .rst_n(rst_n), .sync_din(wptr_gray), .sync_dout(wptr_gray_sync));
    assign wptr_sync_bin = gray2bin_func(wptr_gray_sync, WP+1);

    //  GRAYED RD POINTER
    assign rptr_gray = bin2gray_func(rptr_bin, WP+1);
    sync#(
        .WIDTH(WP+1),
        .STAGE(2)
    ) u_sync_rd (.clk(clk_wr), .rst_n(rst_n), .sync_din(rptr_gray), .sync_dout(rptr_gray_sync));
    assign rptr_sync_bin = gray2bin_func(rptr_gray_sync, WP+1);
    //

    always @(posedge clk_wr or negedge rst_n) begin
        if (rst_n==1'b0)
            wptr_bin <= 0;
        else begin
            if (wr&&!full) begin
                fifo[wptr_bin[WP-1:0]] <= din;
                wptr_bin <= wptr_bin+1;
            end
        end
    end

    always @(posedge clk_rd or negedge rst_n) begin
        if (rst_n==1'b0) begin
            rptr_bin <= 0;
        end
        else begin
            vld <= 1'b0;
            if (rd&&!empty) begin
                vld <= 1'b1;
                dout<= fifo[rptr_bin[WP-1:0]];
                rptr_bin <= rptr_bin+1;
            end
        end
    end
    
    assign full     = (wptr_bin-rptr_sync_bin>=DEP)? 1'b1: 1'b0;
    assign afull    = ((full==1'b1)&&(wptr_bin-rptr_sync_bin>=DEP-1))? 1'b1: 1'b0;
    assign empty    = (rptr_bin==wptr_sync_bin)? 1'b1: 1'b0;

endmodule

`endif  //  `ifndef PKT_AFIFO__V
