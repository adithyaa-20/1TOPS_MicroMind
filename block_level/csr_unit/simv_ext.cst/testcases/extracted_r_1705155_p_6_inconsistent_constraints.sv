class c_1705155_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705155_6;
    c_1705155_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz10x1xx0xxxx01x0zz0xx1z11zxz00zxzxxzxzzzzzzzxxxxzzxzzxxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
