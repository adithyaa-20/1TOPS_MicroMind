class c_1700106_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700106_6;
    c_1700106_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzxx1zzx100zzxx01111z01x1z0xx0xzzxzxxxxxzzzzzzxzxxzzxxzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
