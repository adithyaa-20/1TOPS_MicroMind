class c_1700188_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700188_6;
    c_1700188_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x0xzzzzx0xz001z0xz10xz1zz0z0xxxzxzxzxxzzxxzxxxzzxzxzzxzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
