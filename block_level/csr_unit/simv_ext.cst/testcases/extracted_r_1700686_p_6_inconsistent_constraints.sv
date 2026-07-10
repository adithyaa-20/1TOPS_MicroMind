class c_1700686_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700686_6;
    c_1700686_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x1001xx1000xxz0zz01zx1z01z1z1xzzxxzzzzzxxxxxzxzzxzzzzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
