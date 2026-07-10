class c_1703872_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703872_6;
    c_1703872_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxxzx0zzz0xzz1x1xxxzx00x000zx11zzxzxzxxzxxzxzzxzxzxzzzzzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
