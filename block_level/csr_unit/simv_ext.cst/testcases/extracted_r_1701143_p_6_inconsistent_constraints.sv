class c_1701143_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701143_6;
    c_1701143_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0xx11xz011x11z00z10z110zz0zx0zxxxzxxzxzxxxxzxxxzxzxxxzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
