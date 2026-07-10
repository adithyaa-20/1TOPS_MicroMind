class c_1705009_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705009_6;
    c_1705009_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx0x00z100xxz1xz00zz101z00z01xxxzzzzxzzxzzzxzzzxzzzzxxzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
