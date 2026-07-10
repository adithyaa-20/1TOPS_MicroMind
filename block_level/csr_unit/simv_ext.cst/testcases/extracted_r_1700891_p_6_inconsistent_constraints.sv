class c_1700891_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700891_6;
    c_1700891_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0x1x00z111101zxzzx110xzz010zzxzzxzzzzxzxzzxzzzzzxzzzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
