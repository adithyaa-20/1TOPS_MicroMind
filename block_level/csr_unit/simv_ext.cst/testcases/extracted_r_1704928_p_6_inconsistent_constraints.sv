class c_1704928_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704928_6;
    c_1704928_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zz00z00z0zz1zx1z0x0xz1zz0x1z1zxzzzxzzxzxzxxxzzzxzzxzzxxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
