class c_1701444_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701444_6;
    c_1701444_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx0zxx1z1001xxxx01z00x0x1zxx10zxxxzxzxzzxzxxxxzxxzxzzxxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
