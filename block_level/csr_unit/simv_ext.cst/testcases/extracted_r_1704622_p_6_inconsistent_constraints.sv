class c_1704622_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704622_6;
    c_1704622_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10111z00xx1zz1zx11xz1z01xx01z0xzzzzxxxzzxxxxxzxzxzzxxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
