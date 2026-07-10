class c_1704689_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704689_6;
    c_1704689_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000z11111111xz0zxzz0100z1zzxzzxzzxxzxxxzxzxxzzxzzzxxxzzzzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
