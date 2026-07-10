class c_1701941_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701941_6;
    c_1701941_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx001011zxzz1x1zzxz1110000z11xxxzzzzxxzzzxxzxxxxzzxzxxzxxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
