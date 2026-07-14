class c_119_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_119_5;
    c_119_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxxx10xx0x0x01xxxxx0x0010z1zx01xxxxzxzzzxxzxxzxxxzzzzxzzxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
