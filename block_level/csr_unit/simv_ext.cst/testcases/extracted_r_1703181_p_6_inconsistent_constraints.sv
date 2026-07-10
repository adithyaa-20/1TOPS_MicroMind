class c_1703181_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703181_6;
    c_1703181_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000zz1z001z00011xxxxz1x001xx1x1zxxzxxxzxzzxzzxxxxzxzzzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
