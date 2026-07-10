class c_1703257_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703257_6;
    c_1703257_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz1xx0xz010xz11zxx1x010xx0zxz00xxxzxxzxxxzxxxxzxxxxzxzxxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
