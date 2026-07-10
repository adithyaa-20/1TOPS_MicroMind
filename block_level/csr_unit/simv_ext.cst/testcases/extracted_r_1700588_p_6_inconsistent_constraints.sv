class c_1700588_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700588_6;
    c_1700588_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x0z00xz1zzxz1101z10x00zz0xx0zzxxzzzxzxzzxzzxzzxxzxxzxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
