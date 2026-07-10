class c_1700916_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700916_6;
    c_1700916_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x00zxx01x0zz1zzzzz1xz000xx100xxxxzxzxzxxzxxzxxzzxzzzxxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
