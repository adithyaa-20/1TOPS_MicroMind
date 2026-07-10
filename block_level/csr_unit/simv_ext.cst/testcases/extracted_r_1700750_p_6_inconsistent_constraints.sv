class c_1700750_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700750_6;
    c_1700750_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz11z0z1zx100zzxx0x1xzx0zxx11xzzxxzzxxzzzzzxzxxxzzzxzzxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
