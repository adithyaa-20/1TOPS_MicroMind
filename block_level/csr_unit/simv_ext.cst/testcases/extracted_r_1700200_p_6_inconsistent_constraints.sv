class c_1700200_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700200_6;
    c_1700200_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx110xzx1zx0z0xx1zzxz0z0xz011xzzxxzxxxzxzzxxzxzxzzxxzzxxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
