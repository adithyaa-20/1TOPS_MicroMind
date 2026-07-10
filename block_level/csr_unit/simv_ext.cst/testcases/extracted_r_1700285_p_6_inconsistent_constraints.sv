class c_1700285_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700285_6;
    c_1700285_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11111011z0z1zz10xzxxx1z0x111z0z1zxzxxzxxxzzxxzxzxzxzzxzxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
