class c_1700586_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700586_6;
    c_1700586_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00000xxx010000z1zxzzxxzx1z0x0z1zxxxxxzzxzxzxzxxzxxzxzxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
