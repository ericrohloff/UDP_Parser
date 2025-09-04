module top;
    reg clk;
    logic rst;
    reg [7:0] data;
    reg valid;
    integer fd, r;

    wire[47:0] dest_mac, src_mac;
    wire [15:0] eth_type;
    wire header_valid;

    eth_parse dut (
        .clk(clk),
        .rst(rst),
        .byte_in(data),
        .byte_valid(valid),
        .dest_mac(dest_mac),
        .src_mac(src_mac),
        .eth_type(eth_type),
        .header_valid(header_valid)
    );

// Generate clock signal
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin;
        $dumpfile("wave.vcd");   // name of dump file
        $dumpvars(0, top);       // dump all signals in "top" module
        rst = 1; valid = 0; data = 0;
        #15 valid = 1;
        #20 rst = 0;

        fd = $fopen("tb/packets.hex", "r");
        if (fd == 0) begin
            $display ("Error opening file");
            $finish;
        end

        while (!$feof(fd)) begin
            r = $fscanf(fd, "%h\n", data);
            @(posedge clk);
            valid = 1;        // assert valid *just after* clk edge
            @(posedge clk);
            valid = 0;
        end
        $fclose(fd);

        @(posedge clk);
        if (header_valid) begin
            $display("Dest MAC: %h", dest_mac);
            $display("Src MAC: %h", src_mac);
            $display("Eth Type: %h", eth_type);
        end else begin
            $display("Header not valid");
        end

        #10 rst = 1; #10 rst = 0;

        fd = $fopen("tb/packets.hex", "r");
        if (fd == 0) begin
            $display ("Error opening file second time");
            $finish;
        end
        while (!$feof(fd)) begin
            r = $fscanf(fd, "%h\n", data);
            @(posedge clk);
            valid = 1;
            @(posedge clk);
            valid = 0;
        end
        $fclose(fd);

        @(posedge clk);
        if (header_valid) begin
            $display("Dest MAC: %h", dest_mac);
            $display("Src MAC: %h", src_mac);
            $display("Eth Type: %h", eth_type);
        end else begin
            $display("Header not valid");
        end
        $finish;
    end
endmodule
