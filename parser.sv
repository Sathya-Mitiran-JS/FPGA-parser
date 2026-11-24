`timescale 1ns / 1ps


module parser (
    input logic       clk,
    input logic       rst,
    input logic       start_msg,  // Single bit that indicates the start of a new message
    input logic [7:0] message,    // The data of the message (byte-wise serial)
    input logic       valid,      // Single bit indicating whether the current message byte is valid

    // All message types
    output logic valid_msg,  // Single bit which indicates whether the entire message is valid
    output logic [7:0] msg_type,  // Stores which type of market action the current message encodes
    output logic [15:0] stock_locate,  // Locate code identifying the security
    output logic [15:0] tracking_no,  // Nasdaq internal tracking number
    output logic [47:0] timestamp,  // Nanoseconds since midnight
    output logic [63:0] order_ref_no, // The unique reference number assigned to the order at the time of receipt

    // Add Order (A, F), Order Executed (E, C), Order Cancel (X), Order Replace (U), Trade (P)
    output logic [31:0] shares,  // The total number of shares associated with the order

    // Add Order (A, F), Order Replace (U), Trade (P)
    output logic [31:0] price,  // The display price of the new order

    // Add Order (A, F), Trade (P)
    output logic [7:0] buy_sell, // The type of order being added. “B” = Buy Order. “S” = SellOrder
    // Stock field in messages containing a stock symbol
    output logic [63:0] stock,  // Stock symbol, right padded with spaces

    // Messages containing a match number (E, C, P, Q, B)
    output logic [63:0] match_no,  // The Nasdaq generated day unique Match Number of this execution

    // Order Replace Message (U) only
    output logic[63:0] new_order_ref_no,  // The unique reference number assigned to the new order at the time of receipt

    // Add Order with MPID Attribution Message (F) only
    output logic[31:0] attribution,  // Nasdaq Market participant identifier associated with the entered order

    // Additional message fields
    output logic [7:0] event_code,  // Event code (S)
    output logic [7:0] market_category,  // Market category (R)
    output logic [7:0] financial_status_indicator,  // Financial status indicator (R)
    output logic [31:0] round_lot_size,  // Round lot size (R)
    output logic [7:0] round_lots_only,  // Round lots only (R)
    output logic [7:0] issue_classification,  // Issue classification (R)
    output logic [15:0] issue_sub_type,  // Issue sub type (R)
    output logic [7:0] authenticity,  // Authenticity (R)
    output logic [7:0] short_sale_threshold_indicator,  // Short sale threshold indicator (R)
    output logic [7:0] ipo_flag,  // Ipo flag (R)
    output logic [7:0] luld_reference_price_tier,  // Luld reference price tier (R)
    output logic [7:0] etp_flag,  // Etp flag (R)
    output logic [31:0] etp_leverage_factor,  // Etp leverage factor (R)
    output logic [7:0] inverse_indicator,  // Inverse indicator (R)
    output logic [7:0] trading_state,  // Trading state (H)
    output logic [7:0] trading_reserved,  // Trading reserved (H)
    output logic [31:0] trading_reason,  // Trading reason (H)
    output logic [7:0] reg_sho_action,  // Reg sho action (Y)
    output logic [31:0] mpid,  // Mpid (L)
    output logic [7:0] primary_market_maker,  // Primary market maker (L)
    output logic [7:0] market_maker_mode,  // Market maker mode (L)
    output logic [7:0] market_participant_state,  // Market participant state (L)
    output logic [63:0] mwcb_level_1,  // Mwcb level 1 (V)
    output logic [63:0] mwcb_level_2,  // Mwcb level 2 (V)
    output logic [63:0] mwcb_level_3,  // Mwcb level 3 (V)
    output logic [7:0] breached_level,  // Breached level (W)
    output logic [31:0] ipo_quotation_release_time,  // Ipo quotation release time (K)
    output logic [7:0] ipo_quotation_release_qualifier,  // Ipo quotation release qualifier (K)
    output logic [31:0] ipo_price,  // Ipo price (K)
    output logic [31:0] auction_collar_reference_price,  // Auction collar reference price (J)
    output logic [31:0] upper_auction_collar_price,  // Upper auction collar price (J)
    output logic [31:0] lower_auction_collar_price,  // Lower auction collar price (J)
    output logic [31:0] auction_collar_extension,  // Auction collar extension (J)
    output logic [7:0] market_code,  // Market code (h)
    output logic [7:0] operational_halt_action,  // Operational halt action (h)
    output logic [7:0] printable,  // Printable (C)
    output logic [31:0] execution_price,  // Execution price (C)
    output logic [63:0] cross_shares,  // Cross shares (Q)
    output logic [31:0] cross_price,  // Cross price (Q)
    output logic [7:0] cross_type,  // Cross type (Q,I)
    output logic [63:0] paired_shares,  // Paired shares (I)
    output logic [63:0] imbalance_shares,  // Imbalance shares (I)
    output logic [7:0] imbalance_direction,  // Imbalance direction (I)
    output logic [31:0] far_price,  // Far price (I)
    output logic [31:0] near_price,  // Near price (I)
    output logic [31:0] current_reference_price,  // Current reference price (I)
    output logic [7:0] price_variation_indicator,  // Price variation indicator (I)
    output logic [7:0] rpi_interest_flag  // Rpi interest flag (N)

);

    logic [5:0] byte_idx;  // stores the index of the current byte
    logic count_en;  // determines whether byte_idx should be incremented on the current cycle
    logic message_invalid;  // keeps track of whether an invalid byte has been encountered yet
    logic end_msg; // Single bit that indicates the end of a message
    
    always_ff @(posedge clk or posedge rst) begin

        if (rst) begin
            valid_msg <= 1'd0;
            message_invalid <= 1'b0;
            msg_type <= 8'd0;
            stock_locate <= 16'd0;
            tracking_no <= 16'd0;
            timestamp <= 48'd0;
            order_ref_no <= 64'd0;
            shares <= 32'd0;
            buy_sell <= 8'd0;
            stock <= 64'd0;
            price <= 32'd0;
            match_no <= 64'd0;
            byte_idx <= 6'd0;
            new_order_ref_no <= 64'd0;
            attribution <= 32'd0;
            event_code <= 8'd0;
            market_category <= 8'd0;
            financial_status_indicator <= 8'd0;
            round_lot_size <= 32'd0;
            round_lots_only <= 8'd0;
            issue_classification <= 8'd0;
            issue_sub_type <= 16'd0;
            authenticity <= 8'd0;
            short_sale_threshold_indicator <= 8'd0;
            ipo_flag <= 8'd0;
            luld_reference_price_tier <= 8'd0;
            etp_flag <= 8'd0;
            etp_leverage_factor <= 32'd0;
            inverse_indicator <= 8'd0;
            trading_state <= 8'd0;
            trading_reserved <= 8'd0;
            trading_reason <= 32'd0;
            reg_sho_action <= 8'd0;
            mpid <= 32'd0;
            primary_market_maker <= 8'd0;
            market_maker_mode <= 8'd0;
            market_participant_state <= 8'd0;
            mwcb_level_1 <= 64'd0;
            mwcb_level_2 <= 64'd0;
            mwcb_level_3 <= 64'd0;
            breached_level <= 8'd0;
            ipo_quotation_release_time <= 32'd0;
            ipo_quotation_release_qualifier <= 8'd0;
            ipo_price <= 32'd0;
            auction_collar_reference_price <= 32'd0;
            upper_auction_collar_price <= 32'd0;
            lower_auction_collar_price <= 32'd0;
            auction_collar_extension <= 32'd0;
            market_code <= 8'd0;
            operational_halt_action <= 8'd0;
            printable <= 8'd0;
            execution_price <= 32'd0;
            cross_shares <= 64'd0;
            cross_price <= 32'd0;
            cross_type <= 8'd0;
            paired_shares <= 64'd0;
            imbalance_shares <= 64'd0;
            imbalance_direction <= 8'd0;
            far_price <= 32'd0;
            near_price <= 32'd0;
            current_reference_price <= 32'd0;
            price_variation_indicator <= 8'd0;
            rpi_interest_flag <= 8'd0;
            count_en <= 1'b0;
            end_msg <= 1'b0;
        end else begin

            if (end_msg) begin
                end_msg <= 1'b0;
            end else if (valid && !start_msg) begin
                case (msg_type)
                    8'h41:   end_msg <= (byte_idx == 6'h22);
                    8'h44:   end_msg <= (byte_idx == 6'h11);
                    8'h45:   end_msg <= (byte_idx == 6'h1d);
                    8'h46:   end_msg <= (byte_idx == 6'h26);
                    8'h55:   end_msg <= (byte_idx == 6'h21);
                    8'h58:   end_msg <= (byte_idx == 6'h15);
                    8'h53:   end_msg <= (byte_idx == 6'd10);
                    8'h52:   end_msg <= (byte_idx == 6'd37);
                    8'h48:   end_msg <= (byte_idx == 6'd23);
                    8'h59:   end_msg <= (byte_idx == 6'd18);
                    8'h4C:   end_msg <= (byte_idx == 6'd24);
                    8'h56:   end_msg <= (byte_idx == 6'd33);
                    8'h57:   end_msg <= (byte_idx == 6'd10);
                    8'h4B:   end_msg <= (byte_idx == 6'd26);
                    8'h4A:   end_msg <= (byte_idx == 6'd33);
                    8'h68:   end_msg <= (byte_idx == 6'd19);
                    8'h43:   end_msg <= (byte_idx == 6'd34);
                    8'h50:   end_msg <= (byte_idx == 6'd42);
                    8'h51:   end_msg <= (byte_idx == 6'd38);
                    8'h42:   end_msg <= (byte_idx == 6'd17);
                    8'h49:   end_msg <= (byte_idx == 6'd48);
                    8'h4E:   end_msg <= (byte_idx == 6'd18);
                    default: end_msg <= 1'b0;
                endcase
            end

            if (start_msg && valid) begin
                byte_idx <= 6'd1; // Stores 1 in the counter, which will be the index of the next byte
                count_en <= 1'b1;  // enable counter for next cycle
                msg_type <= message;
                if(message != 8'h41 && message != 8'h44 && message != 8'h45 && message != 8'h46 && message != 8'h55 && message != 8'h58 && message != 8'h53 && message != 8'h52 && message != 8'h48 && message != 8'h59 && message != 8'h4C && message != 8'h56 && message != 8'h57 && message != 8'h4B && message != 8'h4A && message != 8'h68 && message != 8'h43 && message != 8'h50 && message != 8'h51 && message != 8'h42 && message != 8'h49 && message != 8'h4E) begin
                    message_invalid <= 1'b1;
                    byte_idx <= 6'b111111; // Put index out of range so data is not overwritten by in-between message bytes
                    count_en <= 1'b0;
                end else begin
                    message_invalid <= 1'b0;
                end

                // Clear any lingering values from previous messages
                stock_locate <= 16'd0;
                tracking_no <= 16'd0;
                timestamp <= 48'd0;
                order_ref_no <= 64'd0;
                shares <= 32'd0;
                buy_sell <= 8'd0;
                stock <= 64'd0;
                price <= 32'd0;
                match_no <= 64'd0;
                new_order_ref_no <= 64'd0;
                attribution <= 32'd0;
                event_code <= 8'd0;
                market_category <= 8'd0;
                financial_status_indicator <= 8'd0;
                round_lot_size <= 32'd0;
                round_lots_only <= 8'd0;
                issue_classification <= 8'd0;
                issue_sub_type <= 16'd0;
                authenticity <= 8'd0;
                short_sale_threshold_indicator <= 8'd0;
                ipo_flag <= 8'd0;
                luld_reference_price_tier <= 8'd0;
                etp_flag <= 8'd0;
                etp_leverage_factor <= 32'd0;
                inverse_indicator <= 8'd0;
                trading_state <= 8'd0;
                trading_reserved <= 8'd0;
                trading_reason <= 32'd0;
                reg_sho_action <= 8'd0;
                mpid <= 32'd0;
                primary_market_maker <= 8'd0;
                market_maker_mode <= 8'd0;
                market_participant_state <= 8'd0;
                mwcb_level_1 <= 64'd0;
                mwcb_level_2 <= 64'd0;
                mwcb_level_3 <= 64'd0;
                breached_level <= 8'd0;
                ipo_quotation_release_time <= 32'd0;
                ipo_quotation_release_qualifier <= 8'd0;
                ipo_price <= 32'd0;
                auction_collar_reference_price <= 32'd0;
                upper_auction_collar_price <= 32'd0;
                lower_auction_collar_price <= 32'd0;
                auction_collar_extension <= 32'd0;
                market_code <= 8'd0;
                operational_halt_action <= 8'd0;
                printable <= 8'd0;
                execution_price <= 32'd0;
                cross_shares <= 64'd0;
                cross_price <= 32'd0;
                cross_type <= 8'd0;
                paired_shares <= 64'd0;
                imbalance_shares <= 64'd0;
                imbalance_direction <= 8'd0;
                far_price <= 32'd0;
                near_price <= 32'd0;
                current_reference_price <= 32'd0;
                price_variation_indicator <= 8'd0;
                rpi_interest_flag <= 8'd0;

            end else begin
                if (count_en)  // Increment byte_idx if count is enabled
                    byte_idx <= byte_idx + 1;
                if (valid && !message_invalid && end_msg) begin
                    count_en <= 1'b0;
                    byte_idx <= 6'b111111; // Put index out of range so data is not overwritten by in-between message bytes
                end
                if (!valid) begin
                    byte_idx <= 6'b111111; // Put index out of range so data is not overwritten by in-between message bytes
                    count_en <= 1'b0;
                    message_invalid <= 1'b1;
                end else if (valid && !message_invalid && !start_msg) begin
                    // Assigns message to output corresponding to current byte index
                    case (byte_idx)
                        6'd1:  stock_locate[15:8] <= message;
                        6'd2:  stock_locate[7:0] <= message;
                        6'd3:  tracking_no[15:8] <= message;
                        6'd4:  tracking_no[7:0] <= message;
                        6'd5:  timestamp[47:40] <= message;
                        6'd6:  timestamp[39:32] <= message;
                        6'd7:  timestamp[31:24] <= message;
                        6'd8:  timestamp[23:16] <= message;
                        6'd9:  timestamp[15:8] <= message;
                        6'd10: timestamp[7:0] <= message;
                        6'd11: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[63:56] <= message;
                        6'd12: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[55:48] <= message;
                        6'd13: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[47:40] <= message;
                        6'd14: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[39:32] <= message;
                        6'd15: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[31:24] <= message;
                        6'd16: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[23:16] <= message;
                        6'd17: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[15:8] <= message;
                        6'd18: if (msg_type == 8'h41 || msg_type == 8'h46 || msg_type == 8'h45 || msg_type == 8'h43 || msg_type == 8'h58 || msg_type == 8'h44 || msg_type == 8'h55 || msg_type == 8'h50) order_ref_no[7:0] <= message;
                        default: begin
                            case (msg_type)
                                8'h44: begin
                                    // Set sentinel values for unused output signals in D-type message
                                    shares <= 32'd0;
                                    buy_sell <= 8'd0;
                                    stock <= 64'd0;
                                    price <= 32'd0;
                                    match_no <= 64'd0;
                                    new_order_ref_no <= 64'd0;
                                    attribution <= 32'd0;
                                    count_en <= 1'b0;
                                end
                                8'h58: begin
                                    // Set sentinel values for unused output signals in X-type message
                                    buy_sell <= 8'd0;
                                    stock <= 64'd0;
                                    price <= 32'd0;
                                    match_no <= 64'd0;
                                    new_order_ref_no <= 64'd0;
                                    attribution <= 32'd0;
                                    // Set other signals depending on current byte index
                                    case (byte_idx)
                                        6'd19: shares[31:24] <= message;
                                        6'd20: shares[23:16] <= message;
                                        6'd21: shares[15:8] <= message;
                                        6'd22: begin
                                            shares[7:0] <= message;
                                            count_en <= 1'b0;
                                        end

                                    endcase
                                end
                                8'h45: begin
                                    // Set sentinel values for unused output signals in E-type message
                                    buy_sell <= 8'd0;
                                    stock <= 64'd0;
                                    price <= 32'd0;
                                    new_order_ref_no <= 64'd0;
                                    attribution <= 32'd0;
                                    // Set other signals depending on current byte index
                                    case (byte_idx)
                                        6'd19: shares[31:24] <= message;
                                        6'd20: shares[23:16] <= message;
                                        6'd21: shares[15:8] <= message;
                                        6'd22: shares[7:0] <= message;
                                        6'd23: match_no[63:56] <= message;
                                        6'd24: match_no[55:48] <= message;
                                        6'd25: match_no[47:40] <= message;
                                        6'd26: match_no[39:32] <= message;
                                        6'd27: match_no[31:24] <= message;
                                        6'd28: match_no[23:16] <= message;
                                        6'd29: match_no[15:8] <= message;
                                        6'd30: begin
                                            match_no[7:0] <= message;
                                            count_en <= 1'b0;
                                        end
                                    endcase
                                end
                                8'h41: begin
                                    // Set sentinel values for unused output signals in A-type message
                                    match_no <= 64'd0;
                                    new_order_ref_no <= 64'd0;
                                    attribution <= 32'd0;
                                    // Set other signals depending on current byte index
                                    case (byte_idx)
                                        6'd19: buy_sell <= message;
                                        6'd20: shares[31:24] <= message;
                                        6'd21: shares[23:16] <= message;
                                        6'd22: shares[15:8] <= message;
                                        6'd23: shares[7:0] <= message;
                                        6'd24: stock[63:56] <= message;
                                        6'd25: stock[55:48] <= message;
                                        6'd26: stock[47:40] <= message;
                                        6'd27: stock[39:32] <= message;
                                        6'd28: stock[31:24] <= message;
                                        6'd29: stock[23:16] <= message;
                                        6'd30: stock[15:8] <= message;
                                        6'd31: stock[7:0] <= message;
                                        6'd32: price[31:24] <= message;
                                        6'd33: price[23:16] <= message;
                                        6'd34: price[15:8] <= message;
                                        6'd35: begin
                                            price[7:0] <= message;
                                            count_en   <= 1'b0;
                                        end
                                    endcase
                                end
                                8'h55: begin
                                    // Set sentinel values for unused output signals in U-type message
                                    match_no <= 64'd0;
                                    buy_sell <= 8'd0;
                                    stock <= 64'd0;
                                    attribution <= 32'd0;
                                    // Set other signals depending on current byte index
                                    case (byte_idx)
                                        6'd19: new_order_ref_no[63:56] <= message;
                                        6'd20: new_order_ref_no[55:48] <= message;
                                        6'd21: new_order_ref_no[47:40] <= message;
                                        6'd22: new_order_ref_no[39:32] <= message;
                                        6'd23: new_order_ref_no[31:24] <= message;
                                        6'd24: new_order_ref_no[23:16] <= message;
                                        6'd25: new_order_ref_no[15:8] <= message;
                                        6'd26: new_order_ref_no[7:0] <= message;
                                        6'd27: shares[31:24] <= message;
                                        6'd28: shares[23:16] <= message;
                                        6'd29: shares[15:8] <= message;
                                        6'd30: shares[7:0] <= message;
                                        6'd31: price[31:24] <= message;
                                        6'd32: price[23:16] <= message;
                                        6'd33: price[15:8] <= message;
                                        6'd34: begin
                                            price[7:0] <= message;
                                            count_en   <= 1'b0;
                                        end
                                    endcase
                                end
                                8'h46: begin
                                    // Set sentinel values for unused output signals in F-type message
                                    match_no <= 64'd0;
                                    new_order_ref_no <= 64'd0;
                                    // Set other signals depending on current byte index
                                    case (byte_idx)
                                        6'd19: buy_sell <= message;
                                        6'd20: shares[31:24] <= message;
                                        6'd21: shares[23:16] <= message;
                                        6'd22: shares[15:8] <= message;
                                        6'd23: shares[7:0] <= message;
                                        6'd24: stock[63:56] <= message;
                                        6'd25: stock[55:48] <= message;
                                        6'd26: stock[47:40] <= message;
                                        6'd27: stock[39:32] <= message;
                                        6'd28: stock[31:24] <= message;
                                        6'd29: stock[23:16] <= message;
                                        6'd30: stock[15:8] <= message;
                                        6'd31: stock[7:0] <= message;
                                        6'd32: price[31:24] <= message;
                                        6'd33: price[23:16] <= message;
                                        6'd34: price[15:8] <= message;
                                        6'd35: price[7:0] <= message;
                                        6'd36: attribution[31:24] <= message;
                                        6'd37: attribution[23:16] <= message;
                                        6'd38: attribution[15:8] <= message;
                                        6'd39: begin
                                            attribution[7:0] <= message;
                                            count_en <= 1'b0;
                                        end
                                    endcase
                                end
                            endcase
                        end
                    endcase

                case (msg_type)
                        8'h53: begin
                            // Set other signals depending on current byte index (System Event)
                            case (byte_idx)
                                6'd11: event_code <= message;
                            endcase
                        end
                        8'h52: begin
                            // Set other signals depending on current byte index (Stock Directory)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: market_category <= message;
                                6'd20: financial_status_indicator <= message;
                                6'd21: round_lot_size[31:24] <= message;
                                6'd22: round_lot_size[23:16] <= message;
                                6'd23: round_lot_size[15:8] <= message;
                                6'd24: round_lot_size[7:0] <= message;
                                6'd25: round_lots_only <= message;
                                6'd26: issue_classification <= message;
                                6'd27: issue_sub_type[15:8] <= message;
                                6'd28: issue_sub_type[7:0] <= message;
                                6'd29: authenticity <= message;
                                6'd30: short_sale_threshold_indicator <= message;
                                6'd31: ipo_flag <= message;
                                6'd32: luld_reference_price_tier <= message;
                                6'd33: etp_flag <= message;
                                6'd34: etp_leverage_factor[31:24] <= message;
                                6'd35: etp_leverage_factor[23:16] <= message;
                                6'd36: etp_leverage_factor[15:8] <= message;
                                6'd37: etp_leverage_factor[7:0] <= message;
                                6'd38: inverse_indicator <= message;
                            endcase
                        end
                        8'h48: begin
                            // Set other signals depending on current byte index (Stock Trading Action)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: trading_state <= message;
                                6'd20: trading_reserved <= message;
                                6'd21: trading_reason[31:24] <= message;
                                6'd22: trading_reason[23:16] <= message;
                                6'd23: trading_reason[15:8] <= message;
                                6'd24: trading_reason[7:0] <= message;
                            endcase
                        end
                        8'h59: begin
                            // Set other signals depending on current byte index (Reg SHO Short Sale Price Test)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: reg_sho_action <= message;
                            endcase
                        end
                        8'h4C: begin
                            // Set other signals depending on current byte index (Market Participant Position)
                            case (byte_idx)
                                6'd11: mpid[31:24] <= message;
                                6'd12: mpid[23:16] <= message;
                                6'd13: mpid[15:8] <= message;
                                6'd14: mpid[7:0] <= message;
                                6'd15: stock[63:56] <= message;
                                6'd16: stock[55:48] <= message;
                                6'd17: stock[47:40] <= message;
                                6'd18: stock[39:32] <= message;
                                6'd19: stock[31:24] <= message;
                                6'd20: stock[23:16] <= message;
                                6'd21: stock[15:8] <= message;
                                6'd22: stock[7:0] <= message;
                                6'd23: primary_market_maker <= message;
                                6'd24: market_maker_mode <= message;
                                6'd25: market_participant_state <= message;
                            endcase
                        end
                        8'h56: begin
                            // Set other signals depending on current byte index (MWCB Decline Level)
                            case (byte_idx)
                                6'd11: mwcb_level_1[63:56] <= message;
                                6'd12: mwcb_level_1[55:48] <= message;
                                6'd13: mwcb_level_1[47:40] <= message;
                                6'd14: mwcb_level_1[39:32] <= message;
                                6'd15: mwcb_level_1[31:24] <= message;
                                6'd16: mwcb_level_1[23:16] <= message;
                                6'd17: mwcb_level_1[15:8] <= message;
                                6'd18: mwcb_level_1[7:0] <= message;
                                6'd19: mwcb_level_2[63:56] <= message;
                                6'd20: mwcb_level_2[55:48] <= message;
                                6'd21: mwcb_level_2[47:40] <= message;
                                6'd22: mwcb_level_2[39:32] <= message;
                                6'd23: mwcb_level_2[31:24] <= message;
                                6'd24: mwcb_level_2[23:16] <= message;
                                6'd25: mwcb_level_2[15:8] <= message;
                                6'd26: mwcb_level_2[7:0] <= message;
                                6'd27: mwcb_level_3[63:56] <= message;
                                6'd28: mwcb_level_3[55:48] <= message;
                                6'd29: mwcb_level_3[47:40] <= message;
                                6'd30: mwcb_level_3[39:32] <= message;
                                6'd31: mwcb_level_3[31:24] <= message;
                                6'd32: mwcb_level_3[23:16] <= message;
                                6'd33: mwcb_level_3[15:8] <= message;
                                6'd34: mwcb_level_3[7:0] <= message;
                            endcase
                        end
                        8'h57: begin
                            // Set other signals depending on current byte index (MWCB Status)
                            case (byte_idx)
                                6'd11: breached_level <= message;
                            endcase
                        end
                        8'h4B: begin
                            // Set other signals depending on current byte index (IPO Quoting Period Update)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: ipo_quotation_release_time[31:24] <= message;
                                6'd20: ipo_quotation_release_time[23:16] <= message;
                                6'd21: ipo_quotation_release_time[15:8] <= message;
                                6'd22: ipo_quotation_release_time[7:0] <= message;
                                6'd23: ipo_quotation_release_qualifier <= message;
                                6'd24: ipo_price[31:24] <= message;
                                6'd25: ipo_price[23:16] <= message;
                                6'd26: ipo_price[15:8] <= message;
                                6'd27: ipo_price[7:0] <= message;
                            endcase
                        end
                        8'h4A: begin
                            // Set other signals depending on current byte index (LULD Auction Collar)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: auction_collar_reference_price[31:24] <= message;
                                6'd20: auction_collar_reference_price[23:16] <= message;
                                6'd21: auction_collar_reference_price[15:8] <= message;
                                6'd22: auction_collar_reference_price[7:0] <= message;
                                6'd23: upper_auction_collar_price[31:24] <= message;
                                6'd24: upper_auction_collar_price[23:16] <= message;
                                6'd25: upper_auction_collar_price[15:8] <= message;
                                6'd26: upper_auction_collar_price[7:0] <= message;
                                6'd27: lower_auction_collar_price[31:24] <= message;
                                6'd28: lower_auction_collar_price[23:16] <= message;
                                6'd29: lower_auction_collar_price[15:8] <= message;
                                6'd30: lower_auction_collar_price[7:0] <= message;
                                6'd31: auction_collar_extension[31:24] <= message;
                                6'd32: auction_collar_extension[23:16] <= message;
                                6'd33: auction_collar_extension[15:8] <= message;
                                6'd34: auction_collar_extension[7:0] <= message;
                            endcase
                        end
                        8'h68: begin
                            // Set other signals depending on current byte index (Operational Halt)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: market_code <= message;
                                6'd20: operational_halt_action <= message;
                            endcase
                        end
                        8'h43: begin
                            // Set other signals depending on current byte index (Order Executed with Price)
                            case (byte_idx)
                                6'd19: shares[31:24] <= message;
                                6'd20: shares[23:16] <= message;
                                6'd21: shares[15:8] <= message;
                                6'd22: shares[7:0] <= message;
                                6'd23: match_no[63:56] <= message;
                                6'd24: match_no[55:48] <= message;
                                6'd25: match_no[47:40] <= message;
                                6'd26: match_no[39:32] <= message;
                                6'd27: match_no[31:24] <= message;
                                6'd28: match_no[23:16] <= message;
                                6'd29: match_no[15:8] <= message;
                                6'd30: match_no[7:0] <= message;
                                6'd31: printable <= message;
                                6'd32: execution_price[31:24] <= message;
                                6'd33: execution_price[23:16] <= message;
                                6'd34: execution_price[15:8] <= message;
                                6'd35: execution_price[7:0] <= message;
                            endcase
                        end
                        8'h50: begin
                            // Set other signals depending on current byte index (Trade (Non-Cross))
                            case (byte_idx)
                                6'd19: buy_sell <= message;
                                6'd20: shares[31:24] <= message;
                                6'd21: shares[23:16] <= message;
                                6'd22: shares[15:8] <= message;
                                6'd23: shares[7:0] <= message;
                                6'd24: stock[63:56] <= message;
                                6'd25: stock[55:48] <= message;
                                6'd26: stock[47:40] <= message;
                                6'd27: stock[39:32] <= message;
                                6'd28: stock[31:24] <= message;
                                6'd29: stock[23:16] <= message;
                                6'd30: stock[15:8] <= message;
                                6'd31: stock[7:0] <= message;
                                6'd32: price[31:24] <= message;
                                6'd33: price[23:16] <= message;
                                6'd34: price[15:8] <= message;
                                6'd35: price[7:0] <= message;
                                6'd36: match_no[63:56] <= message;
                                6'd37: match_no[55:48] <= message;
                                6'd38: match_no[47:40] <= message;
                                6'd39: match_no[39:32] <= message;
                                6'd40: match_no[31:24] <= message;
                                6'd41: match_no[23:16] <= message;
                                6'd42: match_no[15:8] <= message;
                                6'd43: match_no[7:0] <= message;
                            endcase
                        end
                        8'h51: begin
                            // Set other signals depending on current byte index (Cross Trade)
                            case (byte_idx)
                                6'd11: cross_shares[63:56] <= message;
                                6'd12: cross_shares[55:48] <= message;
                                6'd13: cross_shares[47:40] <= message;
                                6'd14: cross_shares[39:32] <= message;
                                6'd15: cross_shares[31:24] <= message;
                                6'd16: cross_shares[23:16] <= message;
                                6'd17: cross_shares[15:8] <= message;
                                6'd18: cross_shares[7:0] <= message;
                                6'd19: stock[63:56] <= message;
                                6'd20: stock[55:48] <= message;
                                6'd21: stock[47:40] <= message;
                                6'd22: stock[39:32] <= message;
                                6'd23: stock[31:24] <= message;
                                6'd24: stock[23:16] <= message;
                                6'd25: stock[15:8] <= message;
                                6'd26: stock[7:0] <= message;
                                6'd27: cross_price[31:24] <= message;
                                6'd28: cross_price[23:16] <= message;
                                6'd29: cross_price[15:8] <= message;
                                6'd30: cross_price[7:0] <= message;
                                6'd31: match_no[63:56] <= message;
                                6'd32: match_no[55:48] <= message;
                                6'd33: match_no[47:40] <= message;
                                6'd34: match_no[39:32] <= message;
                                6'd35: match_no[31:24] <= message;
                                6'd36: match_no[23:16] <= message;
                                6'd37: match_no[15:8] <= message;
                                6'd38: match_no[7:0] <= message;
                                6'd39: cross_type <= message;
                            endcase
                        end
                        8'h42: begin
                            // Set other signals depending on current byte index (Broken Trade)
                            case (byte_idx)
                                6'd11: match_no[63:56] <= message;
                                6'd12: match_no[55:48] <= message;
                                6'd13: match_no[47:40] <= message;
                                6'd14: match_no[39:32] <= message;
                                6'd15: match_no[31:24] <= message;
                                6'd16: match_no[23:16] <= message;
                                6'd17: match_no[15:8] <= message;
                                6'd18: match_no[7:0] <= message;
                            endcase
                        end
                        8'h49: begin
                            // Set other signals depending on current byte index (Net Order Imbalance Indicator (NOII))
                            case (byte_idx)
                                6'd11: paired_shares[63:56] <= message;
                                6'd12: paired_shares[55:48] <= message;
                                6'd13: paired_shares[47:40] <= message;
                                6'd14: paired_shares[39:32] <= message;
                                6'd15: paired_shares[31:24] <= message;
                                6'd16: paired_shares[23:16] <= message;
                                6'd17: paired_shares[15:8] <= message;
                                6'd18: paired_shares[7:0] <= message;
                                6'd19: imbalance_shares[63:56] <= message;
                                6'd20: imbalance_shares[55:48] <= message;
                                6'd21: imbalance_shares[47:40] <= message;
                                6'd22: imbalance_shares[39:32] <= message;
                                6'd23: imbalance_shares[31:24] <= message;
                                6'd24: imbalance_shares[23:16] <= message;
                                6'd25: imbalance_shares[15:8] <= message;
                                6'd26: imbalance_shares[7:0] <= message;
                                6'd27: imbalance_direction <= message;
                                6'd28: stock[63:56] <= message;
                                6'd29: stock[55:48] <= message;
                                6'd30: stock[47:40] <= message;
                                6'd31: stock[39:32] <= message;
                                6'd32: stock[31:24] <= message;
                                6'd33: stock[23:16] <= message;
                                6'd34: stock[15:8] <= message;
                                6'd35: stock[7:0] <= message;
                                6'd36: far_price[31:24] <= message;
                                6'd37: far_price[23:16] <= message;
                                6'd38: far_price[15:8] <= message;
                                6'd39: far_price[7:0] <= message;
                                6'd40: near_price[31:24] <= message;
                                6'd41: near_price[23:16] <= message;
                                6'd42: near_price[15:8] <= message;
                                6'd43: near_price[7:0] <= message;
                                6'd44: current_reference_price[31:24] <= message;
                                6'd45: current_reference_price[23:16] <= message;
                                6'd46: current_reference_price[15:8] <= message;
                                6'd47: current_reference_price[7:0] <= message;
                                6'd48: cross_type <= message;
                                6'd49: price_variation_indicator <= message;
                            endcase
                        end
                        8'h4E: begin
                            // Set other signals depending on current byte index (Retail Price Improvement Indicator)
                            case (byte_idx)
                                6'd11: stock[63:56] <= message;
                                6'd12: stock[55:48] <= message;
                                6'd13: stock[47:40] <= message;
                                6'd14: stock[39:32] <= message;
                                6'd15: stock[31:24] <= message;
                                6'd16: stock[23:16] <= message;
                                6'd17: stock[15:8] <= message;
                                6'd18: stock[7:0] <= message;
                                6'd19: rpi_interest_flag <= message;
                            endcase
                        end
                endcase
                end
            end

            // If the overall message is valid and this is the last byte, raise valid_msg for one cycle
            if (valid && !start_msg && !message_invalid && end_msg) begin
                valid_msg <= 1'b1;
            end else begin
                valid_msg <= 1'b0;  // else set to 0
            end
        end

    end

endmodule
