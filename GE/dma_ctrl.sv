`ifndef DMAC_CTRL__V
`define DMAC_CTRL__V

module dma_ctr#(
)(
    input clk,
    input rst_n,
    input [APB_DW-1:0]  reg_0,
    input [APB_DW-1:0]  reg_1,
    input [APB_DW-1:0]  reg_2,
    input [APB_DW-1:0]  reg_3,
    input [APB_DW-1:0]  reg_4,
    input [APB_DW-1:0]  reg_5,
    output              buff_req,
    output[APB_DW-1:0]  buff_addr,
    output              desc_req,
    output[APB_DW-1:0]  desc_addr,        
    input               buff_vld,
    input               desc_vld,
    input [APB_DW-1:0]  desc_data,
    input [APB_DW-1:0]  buff_data,
    output[APB_DW-1:0]  pkt_din,
    output              pkt_wr
);

    reg  [3:0]      cstat;
    logic[3:0]      nstat;
    logic           poll;
    logic           susp_intr;
    logic           tr_fin_intr;
    logic           susp_intr_ena;
    logic           tr_fin_intr_ena;
    logic[5:0]      tr_thr;
    logic           own;
    assign          ic;
    assign          lsf;
    assign          fs;
    assign          ter;
    assign          tch;
    assign[10:0]    tbs2;
    assign[10:0]    tbs1;
    assign          buff1_baddr;
    assign          buff2_baddr;
    assign          nxt_desc_baddr;
    logic           desc_chain;
    logic[31:0]     naddr_desc; //  next address of descriptor
    logic[31:0]     desc_baddr; //  base address of descriptor
    logic           req_desc;
    reg  [31:0]     desc0_r;
    reg  [31:0]     desc1_r;
    reg  [31:0]     desc2_r;
    reg  [31:0]     desc3_r;

    assign poll             = |reg_1;
    assign desc_baddr       = reg_2;
    assign susp_intr        = reg_3[1];
    assign tr_fin_intr      = reg_3[0];
    assign susp_intr_ena    = reg_4[1];
    assign tr_fin_intr_ena  = reg_4[0];
    assign tr_thr           = reg_5[5:0];
    assign own              = desc0_r[31];
    assign ic               = desc1_r[31];
    assign lsf              = desc1_r[30];
    assign fs               = desc1_r[29];
    assign ter              = desc1_r[25];
    assign tch              = desc1_r[24];
    assign tbs2             = desc1_r[21:11];
    assign tbs1             = desc1_r[10: 0];
    assign buff1_baddr      = desc2_r;
    assign buff2_baddr      = desc3_r;
    assign nxt_desc_baddr   = desc3_r;
    reg[10:0]   buff1_cnt_r;
    reg[10:0]   buff2_cnt_r;
    reg[11:0]   buf_cnt;

    
/*
*       
*       | 31| 30| 29|28-26| 25| 24|23-22|21-11|10-00|
*       +---+---+---+-----+---+---+-----+-----+-----+
* TDES0 |OWN|             rsv                       |
*       +---+---+---+-----+---+---+-----+-----+-----+
* TDES1 |IC |LSF| FS|  rsv|TER|TCH|  rsv| TBS2| TBS1|
*       +---+---+---+-----+---+---+-----+-----+-----+
* TDES2 | Buff_1 Addr Ptr, 4B alignment             |
*       +-------------------------------------------+
* TDES3 | Buff_2 Addr Ptr / Nxt Desc Addr           |
*       +-------------------------------------------+
*       
* IC:   Interrupt on Completion
* LSF:  Last segment of a frame
* FS:   First segment of a frame
* TER:  Transmit End of Ring
* TCH:  Second Address Chained
* TBS2: Transmit Buffer 2 Size
* TBS1: Transmit Buffer 1 Size
* TDES2:Buffer 1 Address Pointer to physical address of buffer, 4B alignment
* TDES1:Buffer 2 Address Pointer or Next Descriptor Address, 4B alignment
*/

/*
* contents in afifo
* [35:34]   tail
* [   33]   eop
* [   32]   sop
* [31: 0]   data
*
*/
    assign buff_cnt = buff1_cnt_r + buff2_cnt_r;
    always @(*) begin
        if ((cstat==RD_BUF1)&&(buff_vld==1'b1)) begin
            pkt_din[33:32]=2'b00;
            if ((buff_cnt==0)&&(fs==1'b1)) begin
                pkt_din[32] = 1'b1;
            end
            if ((buff_cnt==0)&&(lsf==1'b1)) begin 
                pkt_din[33] = 1'b1;
                pkt_din[35:34] = ;
            end
            pkt_din[31:0] = buff_data;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (rst_n==1'b0) begin
            cstat <= 0;
            desc_cnt_r <= 0;
            buff1_cnt_r <= 0;
            buff2_cnt_r <=0;
        end
        else begin
            cstat <= nstat;
            case (cstat)
                IDLE: begin
                    desc_cnt_r<=0;
                    buff1_cnt_r <=0;
                    buff2_cnt_r <=0;
                end
                RD_DESC: begin
                    if (desc_vld==1'b1) begin
                        desc_cnt_r <= desc_cnt_r + 1'b1;
                        if (desc_cnt_r[1:0]==0)
                            desc0_r <= desc_data;
                        else if (desc_cnt_r[1:0]==1)
                            desc1_r <= desc_data;
                        else if (desc_cnt_r[1:0]==1)
                            desc2_r <= desc_data;
                        else if (desc_cnt_r[1:0]==1)
                            desc3_r <= desc_data;
                    end
                end
                RD_BUF1: begin
                    if (buff_vld==1'b1) begin
                        if (buff1_cnt_r==0) begin
                            pkt_din[32] <= desc1_r[29];
                            pkt_din[33] <= desc1_r[30];
                        end
                        buff1_cnt_r <= buff1_cnt_r + 1'b1;
                    end
                end
                RD_BUF2: begin
                    if (buff_vld==1'b1) begin
                        buff2_cnt_r <= buff2_cnt_r + 1'b1;
                    end
                end
            endcase
        end
    end

//  desc_addr, desc_req, buff_addr, buff_size, send_pkt
    always @(*) begin
        nstat = cstat;
        case (cstat)
            IDLE: begin
                if (poll==1'b1) begin   //  poll from reg_1
                    nstat = RD_DESC;
                end
            end
            RD_DESC: begin
                desc_req = 1'b0;
                if (desc_cnt_r[2]!=1) begin
                    desc_addr = desc_baddr + (desc_cnt_r<<2);  //  reg_2:  base address of descriptor
                    desc_req = 1'b1;
                    nstat = RD_DESC;
                end
                else begin
                    nstat = CHK_DESC;
            end
            CHK_DESC: begin
                if (own==1) begin   //  DMA owns descriptor
                    if (tch==1'b1) begin            //  chainned descriptor
                        if (tbs1==0) begin          //  empty segm by chainned desc
                            if (lsf==1'b1) begin
                                nstat = IDLE;
                            end
                        end
                        else begin                  //  a valid segm by chainned desc
                            nstat = RD_BUF1;
                            buff_addr = buff1_addr;
                            buff_size = tbs1;
                        end
                    end
                    else begin                      //  ring descriptor
                        if (tbs1==0) begin          //  empty buff1 by ring desc
                            if (lsf==1'b1) begin
                                if (tbs2==0) begin
                                    nstat = IDLE;
                                end
                                else begin
                                    nstat = RD_BUF2;
                                    buff_addr = desc3_r;
                                    buff_size = tbs2;
                                end
                            end
                        end
                        else begin
                            nstat = RD_BUF1;
                            buff_addr = desc2_r;
                            buff_size = tbs2;
                        end
                    end
                end
            end
            RD_BUF1: begin
                buff_req = 1'b0;
                if (buff1_cnt_r!=tbs1) begin
                    buff1_addr = buff1_baddr + (buff1_cnt_r<<2);
                    buff1_req = 1'b1;                    
                    nstat = RD_BUF1;
                end 
                else begin
                    send_pkt = 1'b1; 
                    nstat = RD_BUF2;
                end
            end
            RD_BUF2: begin
                buff_req = 1'b0;
                if (buff_left!=0) begin    
                    buff_req  = 1'b1;
                    buff_addr = buff_size - 4;
                end
            end
            SUSP: begin
            end
        endcase //  case (cstat)
    end

endmodule

`endif  //  `ifndef DMAC_CTRL__V
