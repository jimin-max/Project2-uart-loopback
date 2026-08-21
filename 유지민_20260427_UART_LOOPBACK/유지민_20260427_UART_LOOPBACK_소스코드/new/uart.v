`timescale 1ns / 1ps

module uart (

    input        clk,
    input        rst,
    input        tx_start,
    input  [7:0] tx_data,
    input        rx,
    output [7:0] rx_data,
    output       rx_done,
    output       tx_busy,
    output       tx
);

    wire w_b_tick;

    uart_tx U_UART_TX (
        .clk     (clk)      ,
        .rst     (rst)      ,
        .tx_start(tx_start) ,  // start trigger (외부 입력)
        .tx_data (tx_data)  ,
        .b_tick  (w_b_tick) ,
        .tx_busy (tx_busy)  ,
        .tx      (tx)
    );

    uart_rx U_UART_RX (
        .clk    (clk)       ,
        .rst    (rst)       ,
        .b_tick (w_b_tick)  ,
        .rx     (rx)        ,
        .rx_data(rx_data)   ,
        .rx_done(rx_done)
    );

    baud_tick_gen U_BAUD_TICK_GEN (
        .clk     (clk),
        .rst     (rst),
        .o_b_tick(w_b_tick)
    );

endmodule

