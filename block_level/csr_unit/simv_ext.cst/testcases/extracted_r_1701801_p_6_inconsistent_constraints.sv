class c_1701801_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701801_6;
    c_1701801_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz01zxx0zxx1101zx01x0x1z010xx01xxzzxxzxzzxzxzzzxxxzxxzzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
