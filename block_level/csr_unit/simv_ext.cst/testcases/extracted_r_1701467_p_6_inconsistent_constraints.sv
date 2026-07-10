class c_1701467_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701467_6;
    c_1701467_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1z0x1xzx001xzz0z00xzz1x1zz10xzzzxzxzxxzxzxzzxxxxxxxxzxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
