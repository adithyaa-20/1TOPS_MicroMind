class c_1704075_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704075_6;
    c_1704075_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01100z001xzxxxx100xzxz00xxzx1xzxxzxzzzzzzzzzzxxxxxzzxxxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
