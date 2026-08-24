`timescale 1ns / 1ps

// baud tick * 16
module baud_tick_gen (
    input clk,
    input rst,
    output reg o_b_tick
);

    // baud tick 9600bps(=hz) tick gen
    parameter F_COUNT = 100_000_000 / (9600 * 16);  //입력 clk = 100MHz
    parameter WIDTH = $clog2(
        F_COUNT
    ) - 1;  // Coding 쉽게 하려고 parameter 생성

    reg [WIDTH:0] counter_reg; // 변수를 만들어서 값을 대입하려고 reg 선언

    always @(posedge clk, posedge rst) begin  //rst과 clk은 비동기
        if (rst) begin
            counter_reg <= 1'b0; // non-blocking 연산
            o_b_tick    <= 1'b0; // FF 생성
        end else begin
            // 주기 9600hz
            counter_reg <= counter_reg + 1;
            //o_b_tick <= 1'b0;
            if (counter_reg == F_COUNT - 1) begin
                counter_reg <= 0;
                o_b_tick <= 1'b1;
            end else begin
                o_b_tick <= 1'b0;
            end
        end
    end

endmodule