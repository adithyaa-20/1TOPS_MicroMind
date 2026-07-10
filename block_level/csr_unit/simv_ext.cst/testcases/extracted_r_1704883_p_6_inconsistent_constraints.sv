class c_1704883_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704883_6;
    c_1704883_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1zzz100z0zz11x00000x11xz0111zxxxxxzzxzzzxxzzxxxzzxxzzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
