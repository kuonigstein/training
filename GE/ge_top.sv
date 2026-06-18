`ifndef GE_TOP__V
`define GE_TOP__V

module ge_top #(
    parameter APB_AW=10,
    parameter APB_DW=8,
    parameter FRM_AW=10,
    parameter FRM_DW=8,
)(
//  CR
    input   pclk,           //  APB clk, 400MHz
    input   clk_tx_i,       //  packet send clk, 125MHz
    input   rst_clk_tx_n,   //  reset
    output  interrupt,      //  1'b1 stand for assertion, in pclk domain

//  Transmition
    output          pkt_valid,
    output          pkt_sop,
    output          pkt_eop,
    output [8:0]    pkt_data,

//  APB Slave
    input           s_psel,
    input           s_penable,
    input           s_pwrite,
    input [31:0]    s_paddr,
    input [31:0]    s_pwdata,
    output          s_pready,
    output[31:0]    s_prdata,

//  APB Master
    output          m_psel,
    output          m_penable,
    output          m_pwrite,
    output[31:0]    m_paddr,
    output[31:0]    m_pwdata,
    input           m_pready,
    input [31:0]    m_prdata
);

apbm u_apbm#(
    .APB_AW(32),
    .APB_DW(32)
)(
    .psel   (m_psel),
    .pena   (m_penable),
    .pwrite (m_pwrite),
    .paddr  (m_paddr),
    .pready (m_pready),
    .prdata (m_prdata)
);

apbs u_apbs#(
    .APB_AW(32),
    .APB_DW(32)
)(
    .psel   (s_psel),
    .pena   (s_penable),
    .pwrite (s_pwrite),
    .paddr  (s_paddr),
    .pwdata (s_pwdata),
    .pready (s_pready),
    .prdata (s_prdata),
    .poll   (poll)
);

afifo u_afifo#(
)(
);

endmodule: ge_top

`endif  //  `ifndef GE_TOP__V
