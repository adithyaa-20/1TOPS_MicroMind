class c_1700761_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700761_6;
    c_1700761_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz110x1x0zz001001z1x100001zxx00zxzxzxxxxxxxxzxxzzzxxzzzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
