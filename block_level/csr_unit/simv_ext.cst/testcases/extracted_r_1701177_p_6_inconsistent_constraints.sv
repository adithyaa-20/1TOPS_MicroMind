class c_1701177_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701177_6;
    c_1701177_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxz11z01xx0z00zxx1zz11zzx0zzx1xzxxxzzzxzzzxzxzzxxxxxzxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
