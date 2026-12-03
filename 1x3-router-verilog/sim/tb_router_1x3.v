`timescale 1ns / 1ps

module tb_router_1x3;
    reg clk;
    reg rst_n;
    reg in_valid;
    wire in_ready;
    reg [7:0] in_data;

    wire out0_valid;
    reg  out0_ready;
    wire [7:0] out0_data;
    wire out1_valid;
    reg  out1_ready;
    wire [7:0] out1_data;
    wire out2_valid;
    reg  out2_ready;
    wire [7:0] out2_data;
    wire error_pulse;
    integer errors;

    router_1x3 dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out0_valid(out0_valid), .out0_ready(out0_ready), .out0_data(out0_data),
        .out1_valid(out1_valid), .out1_ready(out1_ready), .out1_data(out1_data),
        .out2_valid(out2_valid), .out2_ready(out2_ready), .out2_data(out2_data),
        .error_pulse(error_pulse)
    );

    always #5 clk = ~clk;

    task send_packet;
        input [7:0] packet;
        begin
            wait (in_ready === 1'b1);
            @(negedge clk);
            in_data  = packet;
            in_valid = 1'b1;
            @(negedge clk);
            in_valid = 1'b0;
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        in_valid = 0;
        in_data = 0;
        out0_ready = 0;
        out1_ready = 0;
        out2_ready = 0;
        errors = 0;

        repeat (2) @(negedge clk);
        rst_n = 1;

        // Destination 00 -> output 0. Check data is held until ready.
        send_packet(8'h2A);
        wait (out0_valid === 1'b1);
        if (out0_data !== 8'h2A) begin
            $display("FAIL: port 0 data mismatch: %h", out0_data);
            errors = errors + 1;
        end
        repeat (2) begin
            @(negedge clk);
            if (out0_valid !== 1'b1 || out0_data !== 8'h2A) begin
                $display("FAIL: port 0 did not hold valid/data while not ready");
                errors = errors + 1;
            end
        end
        @(negedge clk); out0_ready = 1'b1;
        @(negedge clk); out0_ready = 1'b0;
        wait (in_ready === 1'b1);

        // Destination 01 -> output 1.
        send_packet(8'h55);
        wait (out1_valid === 1'b1);
        if (out1_data !== 8'h55) begin
            $display("FAIL: port 1 data mismatch: %h", out1_data);
            errors = errors + 1;
        end
        @(negedge clk); out1_ready = 1'b1;
        @(negedge clk); out1_ready = 1'b0;
        wait (in_ready === 1'b1);

        // Destination 10 -> output 2.
        send_packet(8'hA6);
        wait (out2_valid === 1'b1);
        if (out2_data !== 8'hA6) begin
            $display("FAIL: port 2 data mismatch: %h", out2_data);
            errors = errors + 1;
        end
        @(negedge clk); out2_ready = 1'b1;
        @(negedge clk); out2_ready = 1'b0;
        wait (in_ready === 1'b1);

        // Destination 11 is invalid and must raise a one-cycle error pulse.
        send_packet(8'hC3);
        if (error_pulse !== 1'b1) begin
            $display("FAIL: invalid destination did not raise error_pulse");
            errors = errors + 1;
        end
        @(negedge clk);
        if (error_pulse !== 1'b0) begin
            $display("FAIL: error_pulse was not one cycle");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ROUTER TESTS PASSED");
        else
            $display("ROUTER TESTS FAILED: %0d error(s)", errors);
        $finish;
    end
endmodule
