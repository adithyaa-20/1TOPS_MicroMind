class c_1705124_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705124_6;
    c_1705124_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzx0z10z1zx1xz00xzxxxx000x01xzzxzxzxzzzxzzzzzzzzxzzzzzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
