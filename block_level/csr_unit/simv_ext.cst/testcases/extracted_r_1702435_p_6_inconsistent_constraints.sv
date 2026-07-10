class c_1702435_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702435_6;
    c_1702435_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0xx0zzxz1z111011xzz0x111x000zxzxxxzxxxxxzzzzzzxxxzxzzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
