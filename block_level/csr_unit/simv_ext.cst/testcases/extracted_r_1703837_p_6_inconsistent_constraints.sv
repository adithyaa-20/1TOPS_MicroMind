class c_1703837_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703837_6;
    c_1703837_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x00xz0zxzxz0zxx0xx1z0z0xz0011zzxxxxxzxxzzzzxxxzzzzxxxxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
