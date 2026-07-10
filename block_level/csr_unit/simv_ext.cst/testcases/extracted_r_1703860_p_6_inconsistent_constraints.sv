class c_1703860_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703860_6;
    c_1703860_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz01zxzx101xzx1z011zx0z1zx00zz0zzzzxzxxxzzzxzxzzxxxzxxzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
