class c_1701569_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701569_6;
    c_1701569_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0111zzz0x1111z101xz0z11z1x0zxxxxxxzxzxxzxzzzzzzzzxxzzzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
