class c_1704526_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704526_6;
    c_1704526_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x0x1xxzxzz10x11z11zz00001x010zzxzzxxxzzxzxzxxzzzxzxzzxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
