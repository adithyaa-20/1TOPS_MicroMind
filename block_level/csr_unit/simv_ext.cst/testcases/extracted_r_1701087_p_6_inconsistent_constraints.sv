class c_1701087_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701087_6;
    c_1701087_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1z10xzz0zx001zx00x00zzxx1001xzxxxzxzzxxzzzxzxxzxzxzzzxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
