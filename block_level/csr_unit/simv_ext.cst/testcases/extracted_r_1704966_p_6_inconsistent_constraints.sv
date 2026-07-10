class c_1704966_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704966_6;
    c_1704966_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11z101z01x10zzxz1z1zzzx1xxz101xxxzzzxxzxzzzzzzxzxzxxzxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
