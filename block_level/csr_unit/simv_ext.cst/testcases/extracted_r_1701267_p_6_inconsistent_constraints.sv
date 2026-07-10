class c_1701267_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701267_6;
    c_1701267_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xxxx1x111z1z01zz1z1100zzzz1z1zxxzzxxxzzzzzxzxzzxxxzzzxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
