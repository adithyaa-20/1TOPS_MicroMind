class c_1700650_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700650_6;
    c_1700650_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000zzx101xz01x1z1zzx0zz1z0z1z0x0xzxzzzxxzxzzxxzxxxzzxzzxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
