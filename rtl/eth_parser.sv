
// Define ethernet parser signals
module eth_parse (
    input logic clk,
    input logic rst,
    input logic[7:0] byte_in,
    input logic byte_valid,

    output logic[47:0] dest_mac,
    output logic[47:0] src_mac,
    output logic[15:0] eth_type,
    output logic header_valid
);

// define states for the state machine
typedef enum logic[2:0] {
    IDLE,
    READ_DST,
    READ_SRC,
    READ_TYPE,
    READ_PAYLOAD,
    DONE
} state_t;

state_t state;
int byte_count;

// State machine parses the ethernet header
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
        byte_count <= 0;
        dest_mac <= 0;
        src_mac <= 0;
        eth_type <= 0;
        header_valid <= 0;
    end else if (byte_valid) begin
        case (state)

            IDLE: begin
                header_valid <= 0;
                dest_mac[47:40] <= byte_in;
                byte_count <= 1;
                state <= READ_DST;
            end

            READ_DST: begin
                case(byte_count)
                    1: dest_mac[39:32] <= byte_in;
                    2: dest_mac[31:24] <= byte_in;
                    3: dest_mac[23:16] <= byte_in;
                    4: dest_mac[15:8]  <= byte_in;
                    5: dest_mac[7:0]   <= byte_in;
                endcase
                if (byte_count == 5) begin
                    state <= READ_SRC;
                    byte_count <= 0;
                end else begin
                    byte_count++;
                end
            end

            READ_SRC: begin
                case(byte_count)
                    0: src_mac[47:40] <= byte_in;
                    1: src_mac[39:32] <= byte_in;
                    2: src_mac[31:24] <= byte_in;
                    3: src_mac[23:16] <= byte_in;
                    4: src_mac[15:8]  <= byte_in;
                    5: src_mac[7:0]   <= byte_in;
                endcase
                if (byte_count == 5) begin
                    state <= READ_TYPE;
                    byte_count <= 0;
                end
                byte_count++;
            end

            READ_TYPE: begin
                case(byte_count)
                    0: eth_type[15:8] <= byte_in;
                    1: eth_type[7:0]  <= byte_in;
                endcase
                byte_count++;
                if (byte_count == 2) begin
                    state <= READ_PAYLOAD;
                    header_valid <= 1;
                    byte_count <= 0;
                end
            end

            READ_PAYLOAD: begin
                byte_count++;
            end

            DONE: begin
            end
        endcase
    end
end
endmodule