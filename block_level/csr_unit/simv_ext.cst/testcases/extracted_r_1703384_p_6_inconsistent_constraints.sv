class c_1703384_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703384_6;
    c_1703384_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1xxz1z1xz1z1zx00xx1zxzxzzz1xxzxxzzxzxxxxxxxzxzxzxxxxxzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
