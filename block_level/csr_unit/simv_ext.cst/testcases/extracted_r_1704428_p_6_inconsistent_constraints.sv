class c_1704428_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704428_6;
    c_1704428_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01x001111xxzx01zzzz011x1z11zxzzzzxzzxzzxzxzzxxzxxxzxzzxzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
