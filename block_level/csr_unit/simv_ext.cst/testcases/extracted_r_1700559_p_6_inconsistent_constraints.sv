class c_1700559_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700559_6;
    c_1700559_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zzxzx10zx110z110zz110xz0110z1xzxxxzxxzzzxxxzxzzzzxxxzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
