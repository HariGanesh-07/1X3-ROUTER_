`timescale 1ns / 1ps

// Reference 1x3 router with a one-packet-at-a-time FSM.
// Destination is encoded in in_data[7:6]: 00 -> port 0, 01 -> port 1,
// 10 -> port 2, and 11 -> invalid destination.
module router_1x3 (
    input  wire       clk,
    input  wire       rst_n,

    input  wire       in_valid,
    output wire       in_ready,
    input  wire [7:0] in_data,

    output reg        out0_valid,
    input  wire       out0_ready,
    output reg  [7:0] out0_data,

    output reg        out1_valid,
    input  wire       out1_ready,
    output reg  [7:0] out1_data,

    output reg        out2_valid,
    input  wire       out2_ready,
    output reg  [7:0] out2_data,

    output reg        error_pulse
);
    localparam [1:0] IDLE  = 2'b00;
    localparam [1:0] SEND0 = 2'b01;
    localparam [1:0] SEND1 = 2'b10;
    localparam [1:0] SEND2 = 2'b11;

    reg [1:0] state;

    assign in_ready = (state == IDLE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            out0_valid  <= 1'b0;
            out1_valid  <= 1'b0;
            out2_valid  <= 1'b0;
            out0_data   <= 8'h00;
            out1_data   <= 8'h00;
            out2_data   <= 8'h00;
            error_pulse <= 1'b0;
        end else begin
            error_pulse <= 1'b0;

            case (state)
                IDLE: begin
                    if (in_valid) begin
                        case (in_data[7:6])
                            2'b00: begin
                                out0_data  <= in_data;
                                out0_valid <= 1'b1;
                                state      <= SEND0;
                            end
                            2'b01: begin
                                out1_data  <= in_data;
                                out1_valid <= 1'b1;
                                state      <= SEND1;
                            end
                            2'b10: begin
                                out2_data  <= in_data;
                                out2_valid <= 1'b1;
                                state      <= SEND2;
                            end
                            default: begin
                                error_pulse <= 1'b1;
                                state       <= IDLE;
                            end
                        endcase
                    end
                end

                SEND0: begin
                    if (out0_valid && out0_ready) begin
                        out0_valid <= 1'b0;
                        state      <= IDLE;
                    end
                end

                SEND1: begin
                    if (out1_valid && out1_ready) begin
                        out1_valid <= 1'b0;
                        state      <= IDLE;
                    end
                end

                SEND2: begin
                    if (out2_valid && out2_ready) begin
                        out2_valid <= 1'b0;
                        state      <= IDLE;
                    end
                end

                default: begin
                    state       <= IDLE;
                    out0_valid  <= 1'b0;
                    out1_valid  <= 1'b0;
                    out2_valid  <= 1'b0;
                    error_pulse <= 1'b0;
                end
            endcase
        end
    end
endmodule
