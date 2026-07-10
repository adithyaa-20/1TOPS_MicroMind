class c_1701611_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701611_6;
    c_1701611_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx010z011zz1zx11zzzxxxzxx00z01xxzxxzzzzxxxxxxzxxxzxxzzzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
