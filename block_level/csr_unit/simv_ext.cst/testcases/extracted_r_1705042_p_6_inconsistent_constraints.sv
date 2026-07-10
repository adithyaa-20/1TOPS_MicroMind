class c_1705042_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705042_6;
    c_1705042_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00xzxx00100xx010xxzz0z111z1zzxxzxxxxzzzxxxxxxzxxzxxxzxxxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
