class c_1702668_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702668_6;
    c_1702668_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0xz000101zz10z111z0zxx0xzx0zxxzzzxxzxxzxzxxzxzzxxxzzzzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
