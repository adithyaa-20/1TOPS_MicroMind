class c_1704205_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704205_6;
    c_1704205_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01x1xzz1xz1x1zzz1xz0zzxzx00xzxzzzzxzxzxxzxxzxxzxxxxzzzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
