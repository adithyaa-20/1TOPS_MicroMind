class c_1701935_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701935_6;
    c_1701935_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xx1z11zz001011x1xzzz0z0000x0xxzzxxzzxzzxzxzxzzxzxzzzxxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
