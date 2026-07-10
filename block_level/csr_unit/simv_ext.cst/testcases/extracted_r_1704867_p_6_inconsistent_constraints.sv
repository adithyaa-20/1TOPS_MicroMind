class c_1704867_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704867_6;
    c_1704867_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz0x0zzz10zx00z1z00z0zzz11z1xz1zxzxxzxzzxzxzzxxzzzzxxzzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
