class c_1703012_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703012_6;
    c_1703012_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01zz1x1z11zx0000x1110xzzxx10x0zzxzxxxxzxzzzzzzxxxzzxxzzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
