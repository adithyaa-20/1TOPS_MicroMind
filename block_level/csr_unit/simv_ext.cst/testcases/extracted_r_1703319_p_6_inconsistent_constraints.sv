class c_1703319_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703319_6;
    c_1703319_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00z0z0011xxxxzx0z0xzz10x1000z0zxxzxzzxxxzxxxzxzxxxxzxxxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
