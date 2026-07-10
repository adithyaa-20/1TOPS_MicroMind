class c_1703400_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703400_6;
    c_1703400_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11011xx1x1zzz1z1z1z00111z0xz1z0zxxzxzzzxxzzzzzxxzxzxxxxxzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
