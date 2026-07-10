class c_1701802_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701802_6;
    c_1701802_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00z01xxx0zx100zxx10xxx1zx0zz0zzzxzzxzzzxxxzzxxxzxxxxxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
