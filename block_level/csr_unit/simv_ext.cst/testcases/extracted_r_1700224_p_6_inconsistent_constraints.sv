class c_1700224_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700224_6;
    c_1700224_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110zx1110x1zzzz0xxx1z1zxxxz0010xxzxxxxzxzzzzxxxzzzzxxzxxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
