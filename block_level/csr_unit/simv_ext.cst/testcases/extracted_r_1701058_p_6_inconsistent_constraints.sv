class c_1701058_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701058_6;
    c_1701058_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11110z01x00x0x00z11xzzz00xz10101xzxxzxxxzxzzxxxzzzxxzzzzxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
