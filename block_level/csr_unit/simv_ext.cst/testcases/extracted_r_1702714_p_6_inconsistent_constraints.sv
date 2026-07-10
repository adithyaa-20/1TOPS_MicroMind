class c_1702714_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702714_6;
    c_1702714_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111zx0010z0111x01xzxzzxz111z0z1zzzxzxxxxzzxxzzxxxxzzxzzzzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
