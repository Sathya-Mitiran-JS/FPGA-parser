`timescale 1ns / 1ps

module parser_tb;

    // Clock and reset
    logic clk;
    logic rst;

    // Inputs to parser
    logic start_msg;
    logic end_msg;
    logic [7:0] message;
    logic valid;

    // Outputs from parser
    reg valid_msg;
    reg [7:0] msg_type;
    reg [15:0] stock_locate;
    reg [15:0] tracking_no;
    reg [47:0] timestamp;
    reg [63:0] order_ref_no;
    reg [31:0] shares;
    reg [7:0] buy_sell;
    reg [63:0] stock;
    reg [31:0] price;
    reg [63:0] match_no;
    reg [63:0] new_order_ref_no;
    reg [31:0] attribution;

    // Outputs for the additional message types
    reg [7:0] event_code;
    reg [7:0] market_category;
    reg [7:0] financial_status_indicator;
    reg [31:0] round_lot_size;
    reg [7:0] round_lots_only;
    reg [7:0] issue_classification;
    reg [15:0] issue_sub_type;
    reg [7:0] authenticity;
    reg [7:0] short_sale_threshold_indicator;
    reg [7:0] ipo_flag;
    reg [7:0] luld_reference_price_tier;
    reg [7:0] etp_flag;
    reg [31:0] etp_leverage_factor;
    reg [7:0] inverse_indicator;
    reg [7:0] trading_state;
    reg [7:0] trading_reserved;
    reg [31:0] trading_reason;
    reg [7:0] reg_sho_action;
    reg [31:0] mpid;
    reg [7:0] primary_market_maker;
    reg [7:0] market_maker_mode;
    reg [7:0] market_participant_state;
    reg [63:0] mwcb_level_1;
    reg [63:0] mwcb_level_2;
    reg [63:0] mwcb_level_3;
    reg [7:0] breached_level;
    reg [31:0] ipo_quotation_release_time;
    reg [7:0] ipo_quotation_release_qualifier;
    reg [31:0] ipo_price;
    reg [31:0] auction_collar_reference_price;
    reg [31:0] upper_auction_collar_price;
    reg [31:0] lower_auction_collar_price;
    reg [31:0] auction_collar_extension;
    reg [7:0] market_code;
    reg [7:0] operational_halt_action;
    reg [7:0] printable;
    reg [31:0] execution_price;
    reg [63:0] cross_shares;
    reg [31:0] cross_price;
    reg [7:0] cross_type;
    reg [63:0] paired_shares;
    reg [63:0] imbalance_shares;
    reg [7:0] imbalance_direction;
    reg [31:0] far_price;
    reg [31:0] near_price;
    reg [31:0] current_reference_price;
    reg [7:0] price_variation_indicator;
    reg [7:0] rpi_interest_flag;

    // Instantiate the parser
    parser dut (
        .clk(clk),
        .rst(rst),
        .start_msg(start_msg),
        // .end_msg(end_msg),
        .message(message),
        .valid(valid),
        .valid_msg(valid_msg),
        .msg_type(msg_type),
        .stock_locate(stock_locate),
        .tracking_no(tracking_no),
        .timestamp(timestamp),
        .order_ref_no(order_ref_no),
        .shares(shares),
        .buy_sell(buy_sell),
        .stock(stock),
        .price(price),
        .match_no(match_no),
        .new_order_ref_no(new_order_ref_no),
        .attribution(attribution),
        .event_code(event_code),
        .market_category(market_category),
        .financial_status_indicator(financial_status_indicator),
        .round_lot_size(round_lot_size),
        .round_lots_only(round_lots_only),
        .issue_classification(issue_classification),
        .issue_sub_type(issue_sub_type),
        .authenticity(authenticity),
        .short_sale_threshold_indicator(short_sale_threshold_indicator),
        .ipo_flag(ipo_flag),
        .luld_reference_price_tier(luld_reference_price_tier),
        .etp_flag(etp_flag),
        .etp_leverage_factor(etp_leverage_factor),
        .inverse_indicator(inverse_indicator),
        .trading_state(trading_state),
        .trading_reserved(trading_reserved),
        .trading_reason(trading_reason),
        .reg_sho_action(reg_sho_action),
        .mpid(mpid),
        .primary_market_maker(primary_market_maker),
        .market_maker_mode(market_maker_mode),
        .market_participant_state(market_participant_state),
        .mwcb_level_1(mwcb_level_1),
        .mwcb_level_2(mwcb_level_2),
        .mwcb_level_3(mwcb_level_3),
        .breached_level(breached_level),
        .ipo_quotation_release_time(ipo_quotation_release_time),
        .ipo_quotation_release_qualifier(ipo_quotation_release_qualifier),
        .ipo_price(ipo_price),
        .auction_collar_reference_price(auction_collar_reference_price),
        .upper_auction_collar_price(upper_auction_collar_price),
        .lower_auction_collar_price(lower_auction_collar_price),
        .auction_collar_extension(auction_collar_extension),
        .market_code(market_code),
        .operational_halt_action(operational_halt_action),
        .printable(printable),
        .execution_price(execution_price),
        .cross_shares(cross_shares),
        .cross_price(cross_price),
        .cross_type(cross_type),
        .paired_shares(paired_shares),
        .imbalance_shares(imbalance_shares),
        .imbalance_direction(imbalance_direction),
        .far_price(far_price),
        .near_price(near_price),
        .current_reference_price(current_reference_price),
        .price_variation_indicator(price_variation_indicator),
        .rpi_interest_flag(rpi_interest_flag)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;  // 100MHz clock

    // Task to send a byte
    task send_byte(input [7:0] data, input is_valid, input logic is_start);
        begin
            @(negedge clk);
            start_msg = is_start;
            message = data;
            valid = is_valid;
            @(posedge clk);
            #1;
        end
    endtask

    // Test sequence
    initial begin
        // Initialize signals
        rst = 1;
        start_msg = 0;
        end_msg = 0;
        message = 0;
        valid = 0;
        @(negedge clk);
        rst = 0;

        // Valid "A" type message
        send_byte(8'h41, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 1, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0]
        send_byte(8'h42, 1, 0);  // buy_sell
        send_byte(8'h00, 1, 0);  // shares[31:24]
        send_byte(8'h00, 1, 0);  // shares[23:16]
        send_byte(8'h10, 1, 0);  // shares[15:8]
        send_byte(8'h00, 1, 0);  // shares[7:0]
        send_byte(8'h53, 1, 0);  // stock[63:56] ('S')
        send_byte(8'h54, 1, 0);  // stock[55:48] ('T')
        send_byte(8'h4F, 1, 0);  // stock[47:40] ('O')
        send_byte(8'h43, 1, 0);  // stock[39:32] ('C')
        send_byte(8'h4B, 1, 0);  // stock[31:24] ('K')
        send_byte(8'h20, 1, 0);  // stock[23:16] (' ')
        send_byte(8'h20, 1, 0);  // stock[15:8] (' ')
        send_byte(8'h20, 1, 0);  // stock[7:0] (' ')
        send_byte(8'h00, 1, 0);  // price[31:24]
        send_byte(8'h01, 1, 0);  // price[23:16]
        send_byte(8'h02, 1, 0);  // price[15:8]
        send_byte(8'h03, 1, 0);  // price[7:0], end message
        if (valid_msg !== 1'b1 || msg_type !== 8'h41 || stock_locate !== 16'h0102 || tracking_no !== 16'h0304 || timestamp !== 48'h000102030405 || order_ref_no !== 64'hAABBCCDDEEFF1122 || buy_sell !== 8'h42 || shares !== 32'h00001000 || stock !== 64'h53544F434B202020 || price !== 32'h00010203) $fatal(1, "Original A test failed");

        // In-between message garbage
        send_byte(8'hf8, 1, 0);
        send_byte(8'h32, 0, 0);

        // Invalid "A" type message
        send_byte(8'h41, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 0, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0]
        send_byte(8'h42, 1, 0);  // buy_sell
        send_byte(8'h00, 1, 0);  // shares[31:24]
        send_byte(8'h00, 1, 0);  // shares[23:16]
        send_byte(8'h10, 1, 0);  // shares[15:8]
        send_byte(8'h00, 1, 0);  // shares[7:0]
        send_byte(8'h53, 1, 0);  // stock[63:56] ('S')
        send_byte(8'h54, 1, 0);  // stock[55:48] ('T')
        send_byte(8'h4F, 1, 0);  // stock[47:40] ('O')
        send_byte(8'h43, 1, 0);  // stock[39:32] ('C')
        send_byte(8'h4B, 1, 0);  // stock[31:24] ('K')
        send_byte(8'h20, 1, 0);  // stock[23:16] (' ')
        send_byte(8'h20, 1, 0);  // stock[15:8] (' ')
        send_byte(8'h20, 1, 0);  // stock[7:0] (' ')
        send_byte(8'h00, 1, 0);  // price[31:24]
        send_byte(8'h01, 1, 0);  // price[23:16]
        send_byte(8'h02, 1, 0);  // price[15:8]
        send_byte(8'h03, 1, 0);  // price[7:0], end message

        // Valid "F" type message
        send_byte(8'h46, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 1, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0]
        send_byte(8'h53, 1, 0);  // buy_sell
        send_byte(8'h00, 1, 0);  // shares[31:24]
        send_byte(8'h00, 1, 0);  // shares[23:16]
        send_byte(8'h10, 1, 0);  // shares[15:8]
        send_byte(8'h00, 1, 0);  // shares[7:0]
        send_byte(8'h53, 1, 0);  // stock[63:56] ('S')
        send_byte(8'h54, 1, 0);  // stock[55:48] ('T')
        send_byte(8'h4F, 1, 0);  // stock[47:40] ('O')
        send_byte(8'h43, 1, 0);  // stock[39:32] ('C')
        send_byte(8'h4B, 1, 0);  // stock[31:24] ('K')
        send_byte(8'h20, 1, 0);  // stock[23:16] (' ')
        send_byte(8'h20, 1, 0);  // stock[15:8] (' ')
        send_byte(8'h20, 1, 0);  // stock[7:0] (' ')
        send_byte(8'h00, 1, 0);  // price[31:24]
        send_byte(8'h01, 1, 0);  // price[23:16]
        send_byte(8'h02, 1, 0);  // price[15:8]
        send_byte(8'h03, 1, 0);  // price[7:0]
        send_byte(8'h41, 1, 0);  // attribution[31:24]
        send_byte(8'h44, 1, 0);  // attribution[23:16]
        send_byte(8'h41, 1, 0);  // attribution[15:8]
        send_byte(8'h4D, 1, 0);  // attribution[7:0], end
        if (valid_msg !== 1'b1 || msg_type !== 8'h46 || attribution !== 32'h4144414D || price !== 32'h00010203) $fatal(1, "Original F test failed");

        // Valid "E" Type Message
        send_byte(8'h45, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 1, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0]
        send_byte(8'h00, 1, 0);  // shares[31:24]
        send_byte(8'h00, 1, 0);  // shares[23:16]
        send_byte(8'h10, 1, 0);  // shares[15:8]
        send_byte(8'h00, 1, 0);  // shares[7:0]
        send_byte(8'hAA, 1, 0);  // match_no[63:56]
        send_byte(8'hBB, 1, 0);  // match_no[55:48]
        send_byte(8'hCC, 1, 0);  // match_no[47:40]
        send_byte(8'hDD, 1, 0);  // match_no[39:32]
        send_byte(8'hEE, 1, 0);  // match_no[31:24]
        send_byte(8'hFF, 1, 0);  // match_no[23:16]
        send_byte(8'h67, 1, 0);  // match_no[15:8]
        send_byte(8'h69, 1, 0);  // match_no[7:0] (end message)
        if (valid_msg !== 1'b1 || msg_type !== 8'h45 || match_no !== 64'hAABBCCDDEEFF6769 || shares !== 32'h00001000) $fatal(1, "Original E test failed");

        // Valid "X" Type Message
        send_byte(8'h58, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 1, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0]
        send_byte(8'h00, 1, 0);  // shares[31:24]
        send_byte(8'h00, 1, 0);  // shares[23:16]
        send_byte(8'h10, 1, 0);  // shares[15:8]
        send_byte(8'h00, 1, 0);  // shares[7:0] (end message)
        if (valid_msg !== 1'b1 || msg_type !== 8'h58 || shares !== 32'h00001000) $fatal(1, "Original X test failed");

        // Valid "D" Type Message
        send_byte(8'h44, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 1, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0] (end message)
        if (valid_msg !== 1'b1 || msg_type !== 8'h44 || order_ref_no !== 64'hAABBCCDDEEFF1122) $fatal(1, "Original D test failed");

        // Valid "U" Type Message
        send_byte(8'h55, 1, 1);  // msg_type (start message)
        send_byte(8'h01, 1, 0);  // stock_locate[15:8]
        send_byte(8'h02, 1, 0);  // stock_locate[7:0]
        send_byte(8'h03, 1, 0);  // tracking_no[15:8]
        send_byte(8'h04, 1, 0);  // tracking_no[7:0]
        send_byte(8'h00, 1, 0);  // timestamp[47:40]
        send_byte(8'h01, 1, 0);  // timestamp[39:32]
        send_byte(8'h02, 1, 0);  // timestamp[31:24]
        send_byte(8'h03, 1, 0);  // timestamp[23:16]
        send_byte(8'h04, 1, 0);  // timestamp[15:8]
        send_byte(8'h05, 1, 0);  // timestamp[7:0]
        send_byte(8'hAA, 1, 0);  // order_ref_no[63:56]
        send_byte(8'hBB, 1, 0);  // order_ref_no[55:48]
        send_byte(8'hCC, 1, 0);  // order_ref_no[47:40]
        send_byte(8'hDD, 1, 0);  // order_ref_no[39:32]
        send_byte(8'hEE, 1, 0);  // order_ref_no[31:24]
        send_byte(8'hFF, 1, 0);  // order_ref_no[23:16]
        send_byte(8'h11, 1, 0);  // order_ref_no[15:8]
        send_byte(8'h22, 1, 0);  // order_ref_no[7:0]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[63:56]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[55:48]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[47:40]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[39:32]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[31:24]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[23:16]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[15:8]
        send_byte(8'h67, 1, 0);  // new_order_ref_no[7:0]
        send_byte(8'h00, 1, 0);  // shares[31:24]
        send_byte(8'h00, 1, 0);  // shares[23:16]
        send_byte(8'h10, 1, 0);  // shares[15:8]
        send_byte(8'h00, 1, 0);  // shares[7:0]
        send_byte(8'h00, 1, 0);  // price[31:24]
        send_byte(8'h01, 1, 0);  // price[23:16]
        send_byte(8'h02, 1, 0);  // price[15:8]
        send_byte(8'h03, 1, 0);  // price[7:0], end message
        if (valid_msg !== 1'b1 || msg_type !== 8'h55 || new_order_ref_no !== 64'h6767676767676767 || shares !== 32'h00001000 || price !== 32'h00010203) $fatal(1, "Original U test failed");

        // Invalid message type
        send_byte(8'h5A, 1, 1);  // msg_type (start message)
        send_byte(8'h04, 1, 0);
        send_byte(8'h05, 1, 0);
        send_byte(8'hAA, 1, 0);
        send_byte(8'hBB, 1, 0);
        send_byte(8'hCC, 1, 0);
        send_byte(8'hDD, 1, 0);
        send_byte(8'hEE, 1, 0);
        send_byte(8'hFF, 1, 0);  // end message


        // Additional checks for all 22 message types
        $monitoroff;
        run_regression();
        $display("PASS: original messages and complete 22-type regression (%0d completed frames)", frame_count);

        $finish;
    end

    // Monitor outputs
    initial begin
        $monitor(
            "Time: %0t | valid_msg=%b | msg_type=%h | stock_locate=%h | tracking_no=%h | timestamp=%h | order_ref_no=%h | shares=%h | buy_sell=%h | stock=%h | price=%h | match_no=%h",
            $time, valid_msg, msg_type, stock_locate, tracking_no, timestamp, order_ref_no, shares,
            buy_sell, stock, price, match_no);
    end


    // Test data and counters
    reg [7:0] packet [0:49];
    integer seed = 32'h13579BDF;
    integer frame_count = 0;
    integer check_count = 0;

    function automatic integer message_length(input [7:0] code);
        begin
            case (code)
                8'h53: message_length = 12;
                8'h52: message_length = 39;
                8'h48: message_length = 25;
                8'h59: message_length = 20;
                8'h4C: message_length = 26;
                8'h56: message_length = 35;
                8'h57: message_length = 12;
                8'h4B: message_length = 28;
                8'h4A: message_length = 35;
                8'h68: message_length = 21;
                8'h41: message_length = 36;
                8'h46: message_length = 40;
                8'h45: message_length = 31;
                8'h43: message_length = 36;
                8'h58: message_length = 23;
                8'h44: message_length = 19;
                8'h55: message_length = 35;
                8'h50: message_length = 44;
                8'h51: message_length = 40;
                8'h42: message_length = 19;
                8'h49: message_length = 50;
                8'h4E: message_length = 20;
                default: message_length = 0;
            endcase
        end
    endfunction

    function automatic [7:0] message_type_at(input integer index);
        begin
            case (index)
                0: message_type_at = 8'h53;
                1: message_type_at = 8'h52;
                2: message_type_at = 8'h48;
                3: message_type_at = 8'h59;
                4: message_type_at = 8'h4C;
                5: message_type_at = 8'h56;
                6: message_type_at = 8'h57;
                7: message_type_at = 8'h4B;
                8: message_type_at = 8'h4A;
                9: message_type_at = 8'h68;
                10: message_type_at = 8'h41;
                11: message_type_at = 8'h46;
                12: message_type_at = 8'h45;
                13: message_type_at = 8'h43;
                14: message_type_at = 8'h58;
                15: message_type_at = 8'h44;
                16: message_type_at = 8'h55;
                17: message_type_at = 8'h50;
                18: message_type_at = 8'h51;
                19: message_type_at = 8'h42;
                20: message_type_at = 8'h49;
                21: message_type_at = 8'h4E;
                default: message_type_at = 8'h00;
            endcase
        end
    endfunction

    // Fill a complete message with repeatable, nontrivial byte patterns
    task automatic make_packet(input [7:0] type_code, input integer pattern);
        integer i;
        begin
            for (i = 0; i < message_length(type_code); i = i + 1) begin
                case (pattern)
                    0: packet[i] = (i * 19 + type_code + 7) & 8'hFF;
                    1: packet[i] = 8'h00;
                    2: packet[i] = 8'hFF;
                    3: packet[i] = (i % 2) ? 8'h55 : 8'hAA;
                    4: packet[i] = 8'h80 >> (i % 8);
                    5: packet[i] = 8'h01 << (i % 8);
                    default: packet[i] = $random(seed);
                endcase
            end
            packet[0] = type_code;
        end
    endtask

    // Compare every output to the bytes at its documented ITCH offset
    task automatic check_fields(input [7:0] type_code);
        integer i;
        reg [63:0] expected;
        begin
            if (msg_type !== type_code) $fatal(1, "Incorrect message type %h (expected %h)", msg_type, type_code);
            expected = 0;
            for (i = 0; i < 2; i = i + 1) expected = (expected << 8) | packet[1 + i];
            if (stock_locate !== expected[15:0]) $fatal(1, "Field stock_locate: type %h expected %h got %h", type_code, expected[15:0], stock_locate);
            check_count = check_count + 1;
            expected = 0;
            for (i = 0; i < 2; i = i + 1) expected = (expected << 8) | packet[3 + i];
            if (tracking_no !== expected[15:0]) $fatal(1, "Field tracking_no: type %h expected %h got %h", type_code, expected[15:0], tracking_no);
            check_count = check_count + 1;
            expected = 0;
            for (i = 0; i < 6; i = i + 1) expected = (expected << 8) | packet[5 + i];
            if (timestamp !== expected[47:0]) $fatal(1, "Field timestamp: type %h expected %h got %h", type_code, expected[47:0], timestamp);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h41: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h46: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h45: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h43: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h58: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h44: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h55: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h50: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (order_ref_no !== expected[63:0]) $fatal(1, "Field order_ref_no: type %h expected %h got %h", type_code, expected[63:0], order_ref_no);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h41: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[20 + i];
                8'h46: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[20 + i];
                8'h45: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[19 + i];
                8'h43: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[19 + i];
                8'h58: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[19 + i];
                8'h55: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[27 + i];
                8'h50: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[20 + i];
            endcase
            if (shares !== expected[31:0]) $fatal(1, "Field shares: type %h expected %h got %h", type_code, expected[31:0], shares);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h41: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[32 + i];
                8'h46: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[32 + i];
                8'h55: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[31 + i];
                8'h50: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[32 + i];
            endcase
            if (price !== expected[31:0]) $fatal(1, "Field price: type %h expected %h got %h", type_code, expected[31:0], price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h41: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
                8'h46: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
                8'h50: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (buy_sell !== expected[7:0]) $fatal(1, "Field buy_sell: type %h expected %h got %h", type_code, expected[7:0], buy_sell);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h48: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h59: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h4C: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[15 + i];
                8'h4B: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h4A: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h68: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
                8'h41: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[24 + i];
                8'h46: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[24 + i];
                8'h50: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[24 + i];
                8'h51: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[19 + i];
                8'h49: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[28 + i];
                8'h4E: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (stock !== expected[63:0]) $fatal(1, "Field stock: type %h expected %h got %h", type_code, expected[63:0], stock);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h45: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[23 + i];
                8'h43: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[23 + i];
                8'h50: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[36 + i];
                8'h51: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[31 + i];
                8'h42: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (match_no !== expected[63:0]) $fatal(1, "Field match_no: type %h expected %h got %h", type_code, expected[63:0], match_no);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h55: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (new_order_ref_no !== expected[63:0]) $fatal(1, "Field new_order_ref_no: type %h expected %h got %h", type_code, expected[63:0], new_order_ref_no);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h46: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[36 + i];
            endcase
            if (attribution !== expected[31:0]) $fatal(1, "Field attribution: type %h expected %h got %h", type_code, expected[31:0], attribution);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h53: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (event_code !== expected[7:0]) $fatal(1, "Field event_code: type %h expected %h got %h", type_code, expected[7:0], event_code);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (market_category !== expected[7:0]) $fatal(1, "Field market_category: type %h expected %h got %h", type_code, expected[7:0], market_category);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[20 + i];
            endcase
            if (financial_status_indicator !== expected[7:0]) $fatal(1, "Field financial_status_indicator: type %h expected %h got %h", type_code, expected[7:0], financial_status_indicator);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[21 + i];
            endcase
            if (round_lot_size !== expected[31:0]) $fatal(1, "Field round_lot_size: type %h expected %h got %h", type_code, expected[31:0], round_lot_size);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[25 + i];
            endcase
            if (round_lots_only !== expected[7:0]) $fatal(1, "Field round_lots_only: type %h expected %h got %h", type_code, expected[7:0], round_lots_only);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[26 + i];
            endcase
            if (issue_classification !== expected[7:0]) $fatal(1, "Field issue_classification: type %h expected %h got %h", type_code, expected[7:0], issue_classification);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 2; i = i + 1) expected = (expected << 8) | packet[27 + i];
            endcase
            if (issue_sub_type !== expected[15:0]) $fatal(1, "Field issue_sub_type: type %h expected %h got %h", type_code, expected[15:0], issue_sub_type);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[29 + i];
            endcase
            if (authenticity !== expected[7:0]) $fatal(1, "Field authenticity: type %h expected %h got %h", type_code, expected[7:0], authenticity);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[30 + i];
            endcase
            if (short_sale_threshold_indicator !== expected[7:0]) $fatal(1, "Field short_sale_threshold_indicator: type %h expected %h got %h", type_code, expected[7:0], short_sale_threshold_indicator);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[31 + i];
            endcase
            if (ipo_flag !== expected[7:0]) $fatal(1, "Field ipo_flag: type %h expected %h got %h", type_code, expected[7:0], ipo_flag);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[32 + i];
            endcase
            if (luld_reference_price_tier !== expected[7:0]) $fatal(1, "Field luld_reference_price_tier: type %h expected %h got %h", type_code, expected[7:0], luld_reference_price_tier);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[33 + i];
            endcase
            if (etp_flag !== expected[7:0]) $fatal(1, "Field etp_flag: type %h expected %h got %h", type_code, expected[7:0], etp_flag);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[34 + i];
            endcase
            if (etp_leverage_factor !== expected[31:0]) $fatal(1, "Field etp_leverage_factor: type %h expected %h got %h", type_code, expected[31:0], etp_leverage_factor);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h52: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[38 + i];
            endcase
            if (inverse_indicator !== expected[7:0]) $fatal(1, "Field inverse_indicator: type %h expected %h got %h", type_code, expected[7:0], inverse_indicator);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h48: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (trading_state !== expected[7:0]) $fatal(1, "Field trading_state: type %h expected %h got %h", type_code, expected[7:0], trading_state);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h48: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[20 + i];
            endcase
            if (trading_reserved !== expected[7:0]) $fatal(1, "Field trading_reserved: type %h expected %h got %h", type_code, expected[7:0], trading_reserved);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h48: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[21 + i];
            endcase
            if (trading_reason !== expected[31:0]) $fatal(1, "Field trading_reason: type %h expected %h got %h", type_code, expected[31:0], trading_reason);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h59: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (reg_sho_action !== expected[7:0]) $fatal(1, "Field reg_sho_action: type %h expected %h got %h", type_code, expected[7:0], reg_sho_action);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4C: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (mpid !== expected[31:0]) $fatal(1, "Field mpid: type %h expected %h got %h", type_code, expected[31:0], mpid);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4C: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[23 + i];
            endcase
            if (primary_market_maker !== expected[7:0]) $fatal(1, "Field primary_market_maker: type %h expected %h got %h", type_code, expected[7:0], primary_market_maker);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4C: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[24 + i];
            endcase
            if (market_maker_mode !== expected[7:0]) $fatal(1, "Field market_maker_mode: type %h expected %h got %h", type_code, expected[7:0], market_maker_mode);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4C: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[25 + i];
            endcase
            if (market_participant_state !== expected[7:0]) $fatal(1, "Field market_participant_state: type %h expected %h got %h", type_code, expected[7:0], market_participant_state);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h56: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (mwcb_level_1 !== expected[63:0]) $fatal(1, "Field mwcb_level_1: type %h expected %h got %h", type_code, expected[63:0], mwcb_level_1);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h56: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (mwcb_level_2 !== expected[63:0]) $fatal(1, "Field mwcb_level_2: type %h expected %h got %h", type_code, expected[63:0], mwcb_level_2);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h56: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[27 + i];
            endcase
            if (mwcb_level_3 !== expected[63:0]) $fatal(1, "Field mwcb_level_3: type %h expected %h got %h", type_code, expected[63:0], mwcb_level_3);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h57: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (breached_level !== expected[7:0]) $fatal(1, "Field breached_level: type %h expected %h got %h", type_code, expected[7:0], breached_level);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4B: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (ipo_quotation_release_time !== expected[31:0]) $fatal(1, "Field ipo_quotation_release_time: type %h expected %h got %h", type_code, expected[31:0], ipo_quotation_release_time);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4B: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[23 + i];
            endcase
            if (ipo_quotation_release_qualifier !== expected[7:0]) $fatal(1, "Field ipo_quotation_release_qualifier: type %h expected %h got %h", type_code, expected[7:0], ipo_quotation_release_qualifier);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4B: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[24 + i];
            endcase
            if (ipo_price !== expected[31:0]) $fatal(1, "Field ipo_price: type %h expected %h got %h", type_code, expected[31:0], ipo_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4A: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (auction_collar_reference_price !== expected[31:0]) $fatal(1, "Field auction_collar_reference_price: type %h expected %h got %h", type_code, expected[31:0], auction_collar_reference_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4A: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[23 + i];
            endcase
            if (upper_auction_collar_price !== expected[31:0]) $fatal(1, "Field upper_auction_collar_price: type %h expected %h got %h", type_code, expected[31:0], upper_auction_collar_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4A: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[27 + i];
            endcase
            if (lower_auction_collar_price !== expected[31:0]) $fatal(1, "Field lower_auction_collar_price: type %h expected %h got %h", type_code, expected[31:0], lower_auction_collar_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4A: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[31 + i];
            endcase
            if (auction_collar_extension !== expected[31:0]) $fatal(1, "Field auction_collar_extension: type %h expected %h got %h", type_code, expected[31:0], auction_collar_extension);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h68: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (market_code !== expected[7:0]) $fatal(1, "Field market_code: type %h expected %h got %h", type_code, expected[7:0], market_code);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h68: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[20 + i];
            endcase
            if (operational_halt_action !== expected[7:0]) $fatal(1, "Field operational_halt_action: type %h expected %h got %h", type_code, expected[7:0], operational_halt_action);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h43: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[31 + i];
            endcase
            if (printable !== expected[7:0]) $fatal(1, "Field printable: type %h expected %h got %h", type_code, expected[7:0], printable);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h43: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[32 + i];
            endcase
            if (execution_price !== expected[31:0]) $fatal(1, "Field execution_price: type %h expected %h got %h", type_code, expected[31:0], execution_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h51: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (cross_shares !== expected[63:0]) $fatal(1, "Field cross_shares: type %h expected %h got %h", type_code, expected[63:0], cross_shares);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h51: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[27 + i];
            endcase
            if (cross_price !== expected[31:0]) $fatal(1, "Field cross_price: type %h expected %h got %h", type_code, expected[31:0], cross_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h51: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[39 + i];
                8'h49: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[48 + i];
            endcase
            if (cross_type !== expected[7:0]) $fatal(1, "Field cross_type: type %h expected %h got %h", type_code, expected[7:0], cross_type);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[11 + i];
            endcase
            if (paired_shares !== expected[63:0]) $fatal(1, "Field paired_shares: type %h expected %h got %h", type_code, expected[63:0], paired_shares);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 8; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (imbalance_shares !== expected[63:0]) $fatal(1, "Field imbalance_shares: type %h expected %h got %h", type_code, expected[63:0], imbalance_shares);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[27 + i];
            endcase
            if (imbalance_direction !== expected[7:0]) $fatal(1, "Field imbalance_direction: type %h expected %h got %h", type_code, expected[7:0], imbalance_direction);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[36 + i];
            endcase
            if (far_price !== expected[31:0]) $fatal(1, "Field far_price: type %h expected %h got %h", type_code, expected[31:0], far_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[40 + i];
            endcase
            if (near_price !== expected[31:0]) $fatal(1, "Field near_price: type %h expected %h got %h", type_code, expected[31:0], near_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 4; i = i + 1) expected = (expected << 8) | packet[44 + i];
            endcase
            if (current_reference_price !== expected[31:0]) $fatal(1, "Field current_reference_price: type %h expected %h got %h", type_code, expected[31:0], current_reference_price);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h49: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[49 + i];
            endcase
            if (price_variation_indicator !== expected[7:0]) $fatal(1, "Field price_variation_indicator: type %h expected %h got %h", type_code, expected[7:0], price_variation_indicator);
            check_count = check_count + 1;
            expected = 0;
            case (type_code)
                8'h4E: for (i = 0; i < 1; i = i + 1) expected = (expected << 8) | packet[19 + i];
            endcase
            if (rpi_interest_flag !== expected[7:0]) $fatal(1, "Field rpi_interest_flag: type %h expected %h got %h", type_code, expected[7:0], rpi_interest_flag);
            check_count = check_count + 1;
        end
    endtask

    // Check the valid pulse on the exact final byte (never early or late)
    task automatic send_packet(input [7:0] type_code, input integer pattern);
        integer i;
        integer len;
        begin
            make_packet(type_code, pattern);
            len = message_length(type_code);
            for (i = 0; i < len; i = i + 1) begin
                send_byte(packet[i], 1, (i == 0));
                if (valid_msg !== (i == len - 1)) $fatal(1, "valid_msg timing error type=%h index=%0d len=%0d", type_code, i, len);
            end
            check_fields(type_code);
            frame_count = frame_count + 1;
        end
    endtask

    task automatic pulse_reset;
        begin
            @(negedge clk);
            rst = 1;
            start_msg = 0;
            valid = 0;
            message = 0;
            @(posedge clk);
            #1;
            if (valid_msg !== 0 || stock_locate !== 0 || order_ref_no !== 0 || cross_shares !== 0) $fatal(1, "Reset failed");
            @(negedge clk);
            rst = 0;
        end
    endtask

    // All 22 types, malformed starts, dropped bytes, mid-frame restarts, and resets
    task automatic run_regression;
        integer t, p, k, i, len, selector;
        reg [7:0] type_code;
        begin
            $display("Checking 22 types (directed and extreme data patterns)...");
            for (t = 0; t < 22; t = t + 1) begin
                type_code = message_type_at(t);
                for (p = 0; p < 7; p = p + 1) send_packet(type_code, p);
            end

            $display("Checking 500 randomized packets...");
            for (i = 0; i < 500; i = i + 1) begin
                selector = ($random(seed) & 32'h7fffffff) % 22;
                send_packet(message_type_at(selector), 7);
            end

            $display("Checking ignored bytes between messages...");
            send_packet(8'h41, 0);
            for (i = 0; i < 55; i = i + 1) begin
                send_byte(i[7:0], 1, 0);
                if (valid_msg !== 0) $fatal(1, "Unexpected completion outside message");
            end
            check_fields(8'h41);

            $display("Checking all unsupported type codes...");
            for (t = 0; t < 256; t = t + 1) begin
                if (message_length(t[7:0]) == 0) begin
                    send_byte(t[7:0], 1, 1);
                    if (valid_msg !== 0) $fatal(1, "Unknown type accepted: %h", t[7:0]);
                    for (i = 0; i < 50; i = i + 1) begin
                        send_byte(i[7:0], 1, 0);
                        if (valid_msg !== 0) $fatal(1, "Unknown type completed: %h", t[7:0]);
                    end
                end
            end

            $display("Checking dropped-byte cancellation at every byte index...");
            for (t = 0; t < 22; t = t + 1) begin
                type_code = message_type_at(t);
                len = message_length(type_code);
                for (k = 0; k < len; k = k + 1) begin
                    make_packet(type_code, 0);
                    for (i = 0; i < len; i = i + 1) begin
                        send_byte(packet[i], (i != k), (i == 0));
                        if (valid_msg !== 0) $fatal(1, "Partial frame completed type=%h dropped=%0d", type_code, k);
                    end
                    send_packet(8'h53, 0); // parser must recover on the next start
                end
            end

            $display("Checking mid-message restarts at every byte index...");
            for (t = 0; t < 22; t = t + 1) begin
                type_code = message_type_at(t);
                len = message_length(type_code);
                for (k = 1; k < len; k = k + 1) begin
                    make_packet(type_code, 0);
                    for (i = 0; i < k; i = i + 1) begin
                        send_byte(packet[i], 1, (i == 0));
                        if (valid_msg !== 0) $fatal(1, "Early pulse before restart type=%h byte=%0d", type_code, i);
                    end
                    send_packet(8'h53, 2); // new first byte immediately supersedes old frame
                end
            end

            $display("Checking resets in every partially received message...");
            for (t = 0; t < 22; t = t + 1) begin
                type_code = message_type_at(t);
                len = message_length(type_code);
                for (k = 1; k < len; k = k + 1) begin
                    make_packet(type_code, 3);
                    for (i = 0; i < k; i = i + 1) send_byte(packet[i], 1, (i == 0));
                    pulse_reset();
                    send_packet(8'h53, 0);
                end
            end

            $display("Checking back-to-back messages and no sticky valid_msg...");
            for (t = 0; t < 22; t = t + 1) begin
                send_packet(message_type_at(t), 7);
                send_packet(message_type_at((t + 1) % 22), 7);
                send_byte(8'h00, 0, 0);
                if (valid_msg !== 0) $fatal(1, "valid_msg remains asserted after frame");
            end

            $display("Completed %0d frames; checked %0d decoded fields", frame_count, check_count);
        end
    endtask

endmodule
