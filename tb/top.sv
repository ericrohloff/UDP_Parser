module top;
    reg clk;
    reg [7:0] data;
    integer fd;

// Generate clock signal
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin;
        fd = $fopen("tb/packets.hex", "r");
        if (fd == 0) begin
            $display ("Error opening file");
            $finish;
        end

        while (!$feof(fd)) begin
            $fscanf(fd, "%h\n", data);
            @(posedge clk);
            $display("Byte: %02h", data);
        end

        $fclose(fd);
        $finish;
    end
endmodule
