class c_1703868_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703868_6;
    c_1703868_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx11xxzxx11001001zx011xz10z1zx0xzxxzzzzxzzzxxzxzzzxzzzzzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
