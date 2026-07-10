class c_1702995_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702995_6;
    c_1702995_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx0x000100xxx1zxxz0z1100xzz0xxxzxzxzzzzzzxxxzzzzxxxzxzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
