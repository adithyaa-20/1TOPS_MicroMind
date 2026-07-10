class c_1704433_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704433_6;
    c_1704433_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzxxx1xxx1zzxxz0x10z11z1x01zz1zzxxxzzxzzzxzzxxxxzzxxzxzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
