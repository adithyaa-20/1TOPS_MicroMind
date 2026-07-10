class c_1703026_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703026_6;
    c_1703026_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxx0xz01z00zz0x0z01100xxz01x10xxzzxzzzzzzxxzzzzxzzxzzxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
