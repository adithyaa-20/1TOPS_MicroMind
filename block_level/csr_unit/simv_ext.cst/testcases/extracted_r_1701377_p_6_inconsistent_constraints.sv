class c_1701377_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701377_6;
    c_1701377_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1001x100zxz100111zz0z1xz01zx0zxzzxzzzxzxxxxzxzxxzxzxzzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
