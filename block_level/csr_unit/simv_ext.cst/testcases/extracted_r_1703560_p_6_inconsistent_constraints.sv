class c_1703560_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703560_6;
    c_1703560_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zz1zz001xxx1xzx0x1z01zz1xz0z00xxxzxzzxzxxzxxzzzxzxzxzxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
