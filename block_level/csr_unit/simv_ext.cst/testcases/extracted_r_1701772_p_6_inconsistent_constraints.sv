class c_1701772_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701772_6;
    c_1701772_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z1xxz110x1z0zzzxxx11x00x01zxxxzxxxxxzzzxzzzxzzxzzzxzxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
