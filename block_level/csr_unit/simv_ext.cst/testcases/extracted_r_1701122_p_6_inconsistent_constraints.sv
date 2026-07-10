class c_1701122_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701122_6;
    c_1701122_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzz11x00zzzz1z100zzx0zx0zx00zzzzxxzxxxxxzzxzxzzzxzxzxzxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
