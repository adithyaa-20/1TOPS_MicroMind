class c_1702026_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702026_6;
    c_1702026_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xz01xxxz0xz0xx1xzz11z1x0x1010zzzxzzxzzzzzxxzzxxxzzxzxxzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
