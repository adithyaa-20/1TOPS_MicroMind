class c_1701011_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701011_6;
    c_1701011_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1zzxx0100x0z1101x1xx1z0001xx0xzxxzxzxxxxzxxzxxxzzzzzzxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
