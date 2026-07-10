class c_1703686_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703686_6;
    c_1703686_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100z0x01z1100zzz1z00011x1z1xxxxxzxxzxxzzxxxxxxzzzzzxxxxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
