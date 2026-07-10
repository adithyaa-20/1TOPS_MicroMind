class c_1703074_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703074_6;
    c_1703074_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0zz00z0z000000xzz10z1xz0x110xxxzzxzxxxxzxzxzzxxzxzxxxxzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
