class c_1705111_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705111_6;
    c_1705111_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00zxz1x1xz0z0xz10xzz0zz1000zzzzxzxzxzxzxxzzxxzxzxxxxzxxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
