class c_107_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_107_5;
    c_107_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz1x0zxx110z1xx0zzz110x1zzx11xzzxxxzxzzxxxzzzxxzzzzxxxzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
