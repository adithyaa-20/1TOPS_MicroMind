class c_1704506_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704506_6;
    c_1704506_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10001xz1111x1zxx1zxx001x0x11z1xxxzzzzzxxxxzzxzxxzzzzzzxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
