class c_1702957_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702957_6;
    c_1702957_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z1z0x100x10110xx10zz0x10zx011xzzzzxzxzxzxzzxxxzzxzxzzxzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
