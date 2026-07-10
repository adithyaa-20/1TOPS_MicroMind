class c_1702903_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702903_6;
    c_1702903_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110z101z1zz1x000x1xz1xzzxx00z1zzxzzxzzzzxxxxzxzzzzzzzzxxxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
