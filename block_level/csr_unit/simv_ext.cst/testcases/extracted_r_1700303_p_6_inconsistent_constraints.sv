class c_1700303_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700303_6;
    c_1700303_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z000zzx0x1xxzz1x100110z11z1z01zzxxxxxzxzxxzzzzzxzxzzzzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
