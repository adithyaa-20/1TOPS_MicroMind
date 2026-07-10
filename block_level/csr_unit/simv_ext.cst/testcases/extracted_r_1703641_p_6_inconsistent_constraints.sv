class c_1703641_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703641_6;
    c_1703641_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x1z1001z0zx0xzz10xz10z00x00z1xxxzxzzxxzxzxzxxxxzzxzzzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
