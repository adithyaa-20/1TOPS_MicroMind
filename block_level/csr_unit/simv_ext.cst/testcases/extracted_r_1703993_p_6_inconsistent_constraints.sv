class c_1703993_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703993_6;
    c_1703993_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz110zzzzx000x0x0z1x1xzx11xx11z0xxzxzxzxzzzxxzxzxxzzxzxxxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
