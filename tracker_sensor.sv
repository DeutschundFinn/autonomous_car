module tracker_sensor(
    input logic clk,
    input logic rst,
    input logic [4:0] IR_outs,
    output logic [2:0] state
);
    // TODO: Receive IR outputs and make your own policy.
    // Hint: You can use output state to change your action.
    logic tick;
    timer #(8_000_000) tt(.clk(clk), .rst(rst), .enable(1), .tick(tick));
    logic [2:0] next_state;
    logic [7:0] error_cnt, next_error_cnt;
    always_ff @ (posedge clk, posedge rst) begin
        if(rst) begin
            state <= '0;
            error_cnt <= 8'd0;
        end
        else begin
            state <= next_state;
            error_cnt <= next_error_cnt;
        end
    end
    
    logic [2:0] prev_state;
    always_comb begin
        next_state = state;
        next_error_cnt = error_cnt;
        case (IR_outs)
            //forward
            5'b11011: begin
                next_state = 3'b001;
                prev_state = next_state;
                next_error_cnt = '0;
            end
            //turn left
            5'b10011, 
            5'b10111: begin
                next_state = 3'b101;
                prev_state = next_state;
                next_error_cnt = '0;
            end
            //turn right
            5'b11001, 
            5'b11101: begin
                next_state = 3'b110;
                prev_state = next_state;
                next_error_cnt = '0;
            end
            //rotate left
            5'b00111, 
            5'b01111: begin
                next_state = 3'b011;
                prev_state = next_state;
                next_error_cnt = '0;
            end
            //rotate right
            5'b11100, 
            5'b11110: begin
                next_state = 3'b100;
                prev_state = next_state;
                next_error_cnt = '0;
            end
            default: begin
                if (tick)
                    next_error_cnt = {error_cnt[6:0], 1'b1};

                if (&next_error_cnt) begin
                    case(prev_state)
                        3'b001: next_state = 3'b010;
                        3'b011: next_state = 3'b100;
                        3'b100: next_state = 3'b011;
                        3'b101: next_state = 3'b110;
                        3'b110: next_state = 3'b101;
                        default: next_state = 3'b010;
                    endcase
                end
            end
        endcase
    end
endmodule

module timer #(
    parameter integer COUNT = 50_000_000
)(
    input logic clk,
    input logic rst,
    input logic enable,
    output logic tick
);

    logic [31:0] num;
    logic [31:0] next_num;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            num <= 32'd0;
        end else begin
            num <= next_num;
        end
    end

    assign next_num = (enable == 1'b0) ? 32'd0 :
                    (num == COUNT - 1) ? 32'd0 :
                    num + 1'b1;
    assign tick = enable && (num == COUNT - 1);
endmodule
