class c_1703627_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703627_6;
    c_1703627_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z110x01zx1xzx0x1zx0zx0zx001z001zzzxxzzxzxxxzzxzxzzxxxxxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
