class c_231_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_231_5;
    c_231_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0001z111x10011x0xz1101x101011010xzzzxzzxzzxxxxzxzzxxzxxzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
