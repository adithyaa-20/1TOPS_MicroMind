class c_1701352_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701352_6;
    c_1701352_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx001x0zxxx111z1010zzz0x10x10zxxxzzzxzxzxzxxzxxzzzzzxxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
