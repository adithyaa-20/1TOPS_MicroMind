class c_1703683_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703683_6;
    c_1703683_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x11xz10z1010x1x001zzx100xx010xzxxzxzzxzzzzzxxxxxzzzxzxxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
