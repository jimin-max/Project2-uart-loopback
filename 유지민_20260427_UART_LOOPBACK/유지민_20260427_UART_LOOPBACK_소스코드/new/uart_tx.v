`timescale 1ns / 1ps

module uart_tx (
    input        clk,
    input        rst,
    input        tx_start,  // start trigger (외부 입력)
    input  [7:0] tx_data,
    input        b_tick,
    output       tx_busy,
    output       tx
);

    parameter IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg [2:0] c_state, n_state;  // state을 관리하기 위한 변수 선언
    reg tx_reg, tx_next;  // always 구문 안에서 쓰일 변수 선언
    // tx data register
    reg [7:0] data_reg, data_next;  //data [7:0]의 정보가 담긴 변수
    reg [2:0] bit_cnt_reg, bit_cnt_next;
    reg [3:0] b_tick_cnt_reg, b_tick_cnt_next;
    reg tx_busy_reg, tx_busy_next;

    assign tx = tx_reg; // wire로 내보낼 출력 연결 / 순차 논리로 내보내려고
    assign tx_busy = tx_busy_reg;

    // state register SL (상승엣지마다 next 상태를 reg로 넘김)
    always @(posedge clk, posedge rst) begin
        if (rst) begin
            c_state <= IDLE;
            tx_reg  <= 1'b1; // SET 상태 (우리 IDLE HIGH 상태에서 시작하니까)
            data_reg <= 8'h00;  //초기값 8bit 0으로 설정
            bit_cnt_reg <= 3'b000;
            b_tick_cnt_reg <= 4'h0;
            tx_busy_reg <= 1'b0;
        end else begin
            c_state <= n_state;
            tx_reg <= tx_next;
            data_reg <= data_next;
            bit_cnt_reg <= bit_cnt_next;
            b_tick_cnt_reg <= b_tick_cnt_next;
            tx_busy_reg <= tx_busy_next;
        end
    end

    // next st CL, output
    always @(*) begin
        n_state = c_state;
        tx_next = tx_reg;  // tx output
        data_next = data_reg;
        bit_cnt_next = bit_cnt_reg;  // 초기화, 유지해라
        b_tick_cnt_next = b_tick_cnt_reg;
        tx_busy_next = tx_busy_reg;
        // current state
        case (c_state)
            IDLE: begin  // mealy 출력
                tx_next = 1'b1;
                tx_busy_next = 1'b0;
                if (tx_start == 1) begin
                    tx_busy_next = 1'b1;
                    data_next = tx_data;  // input 8bit을 저장하려고
                    b_tick_cnt_next = 0;
                    n_state = START;
                end else begin
                    n_state = c_state;
                end
            end
            START: begin
                tx_next = 1'b0;
                if (b_tick == 1) begin
                    if (b_tick_cnt_reg == 15) begin
                        b_tick_cnt_next = 0;
                        bit_cnt_next = 3'b000;
                        n_state = DATA;
                end else begin
                    b_tick_cnt_next = b_tick_cnt_reg + 1;
                end
            end
        end
            DATA: begin
                // tx_next = data_reg[bit_cnt_reg]; // PIPO
                // tx output from bit0 of data_reg (0번 비트를 내보냄)
                tx_next = data_reg[0];
                if (b_tick == 1) begin
                    if (b_tick_cnt_reg == 15) begin
                        b_tick_cnt_next = 0;
                        if (bit_cnt_reg == 7) begin
                            n_state = STOP;
                        end else begin
                            // right shift 1bit data register
                            b_tick_cnt_next = 0;
                            data_next = {
                                1'b0, data_reg[7:1]
                            };  // 왼쪽에 0을 추가
                            bit_cnt_next = bit_cnt_reg + 1;
                            n_state = DATA;
                        end
                    end else begin
                        b_tick_cnt_next = b_tick_cnt_reg + 1;
                    end
                end
            end
            STOP: begin
                tx_next = 1'b1;
                if (b_tick == 1) begin
                    if (b_tick_cnt_reg == 15) begin
                        tx_busy_next = 1'b0;
                        n_state = IDLE;
                    end else begin
                        b_tick_cnt_next = b_tick_cnt_reg + 1;
                    end
                end
            end
        endcase
    end
endmodule